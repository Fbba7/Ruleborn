// Writers for the world models' files: a binary glTF of plain meshes (no
// textures: the game's loader puts the baked textures on with its own
// shaders) and 8-bit PNGs, both with Node's own libraries only.

import { writeFileSync } from 'node:fs';
import { deflateSync } from 'node:zlib';

function pad4(buf, fill) {
  const n = (4 - (buf.length % 4)) % 4;
  return n ? Buffer.concat([buf, Buffer.alloc(n, fill)]) : buf;
}

// nodes: [{ name, translation: [x,y,z], pos, nrm, uv, idx }] under one root.
export function writeGlb(file, rootName, nodes, materialName) {
  const views = [], accessors = [], meshes = [], gnodes = [];
  const chunks = [];
  let offset = 0;
  const addView = (typed, target) => {
    const b = pad4(Buffer.from(typed.buffer, typed.byteOffset, typed.byteLength), 0);
    views.push({ buffer: 0, byteOffset: offset, byteLength: typed.byteLength, target });
    chunks.push(b);
    offset += b.length;
    return views.length - 1;
  };
  const addAccessor = (typed, type, comp, target, minmax) => {
    const view = addView(typed, target);
    const per = { SCALAR: 1, VEC2: 2, VEC3: 3, VEC4: 4 }[type];
    const acc = { bufferView: view, componentType: comp, count: typed.length / per, type };
    if (minmax) {
      const mn = Array(per).fill(Infinity), mx = Array(per).fill(-Infinity);
      for (let i = 0; i < typed.length; i++) {
        const c = i % per;
        if (typed[i] < mn[c]) mn[c] = typed[i];
        if (typed[i] > mx[c]) mx[c] = typed[i];
      }
      acc.min = mn;
      acc.max = mx;
    }
    accessors.push(acc);
    return accessors.length - 1;
  };
  for (const n of nodes) {
    const nv = n.pos.length / 3;
    const idx = nv < 65536 ? new Uint16Array(n.idx) : new Uint32Array(n.idx);
    const prim = {
      attributes: {
        POSITION: addAccessor(new Float32Array(n.pos), 'VEC3', 5126, 34962, true),
        NORMAL: addAccessor(new Float32Array(n.nrm), 'VEC3', 5126, 34962, false),
        TEXCOORD_0: addAccessor(new Float32Array(n.uv), 'VEC2', 5126, 34962, false),
      },
      indices: addAccessor(idx, 'SCALAR', nv < 65536 ? 5123 : 5125, 34963, false),
      material: 0,
    };
    // A piece's moving part (a crest, a lantern): its vertices carry red 1
    // in COLOR_0, read by world_model.gdshader's motion.
    if (n.col) prim.attributes.COLOR_0 = addAccessor(new Float32Array(n.col), 'VEC4', 5126, 34962, false);
    meshes.push({ name: n.name, primitives: [prim] });
    const g = { name: n.name, mesh: meshes.length - 1 };
    if (n.translation && n.translation.some((v) => v !== 0)) g.translation = n.translation;
    gnodes.push(g);
  }
  const root = { name: rootName, children: gnodes.map((_, i) => i + 1) };
  const json = {
    asset: { version: '2.0', generator: 'ruleborn tools/art/world' },
    scene: 0,
    scenes: [{ nodes: [0] }],
    nodes: [root, ...gnodes].map((n, i) => (i === 0 ? n : { ...n })),
    meshes,
    materials: [{ name: materialName, pbrMetallicRoughness: { baseColorFactor: [1, 1, 1, 1], metallicFactor: 0, roughnessFactor: 1 } }],
    accessors,
    bufferViews: views,
    buffers: [{ byteLength: offset }],
  };
  const jb = pad4(Buffer.from(JSON.stringify(json), 'utf8'), 0x20);
  const bb = Buffer.concat(chunks);
  const head = Buffer.alloc(12);
  head.writeUInt32LE(0x46546c67, 0);
  head.writeUInt32LE(2, 4);
  head.writeUInt32LE(12 + 8 + jb.length + 8 + bb.length, 8);
  const jh = Buffer.alloc(8);
  jh.writeUInt32LE(jb.length, 0);
  jh.writeUInt32LE(0x4e4f534a, 4);
  const bh = Buffer.alloc(8);
  bh.writeUInt32LE(bb.length, 0);
  bh.writeUInt32LE(0x004e4942, 4);
  writeFileSync(file, Buffer.concat([head, jh, jb, bh, bb]));
}

const CRC = (() => {
  const t = new Uint32Array(256);
  for (let n = 0; n < 256; n++) {
    let c = n;
    for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
    t[n] = c >>> 0;
  }
  return t;
})();
function crc32(buf) {
  let c = 0xffffffff;
  for (let i = 0; i < buf.length; i++) c = CRC[(c ^ buf[i]) & 0xff] ^ (c >>> 8);
  return (c ^ 0xffffffff) >>> 0;
}
function chunk(type, data) {
  const len = Buffer.alloc(4);
  len.writeUInt32BE(data.length, 0);
  const td = Buffer.concat([Buffer.from(type, 'ascii'), data]);
  const crc = Buffer.alloc(4);
  crc.writeUInt32BE(crc32(td), 0);
  return Buffer.concat([len, td, crc]);
}

// rgb: Uint8Array of w*h*ch bytes, rows from the top; ch is 3 or 4.
export function writePng(file, w, h, ch, rgb) {
  const raw = Buffer.alloc((w * ch + 1) * h);
  for (let y = 0; y < h; y++) {
    raw[y * (w * ch + 1)] = 0;
    Buffer.from(rgb.buffer, rgb.byteOffset + y * w * ch, w * ch).copy(raw, y * (w * ch + 1) + 1);
  }
  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(w, 0);
  ihdr.writeUInt32BE(h, 4);
  ihdr[8] = 8;
  ihdr[9] = ch === 4 ? 6 : 2;
  ihdr[10] = 0;
  ihdr[11] = 0;
  ihdr[12] = 0;
  writeFileSync(file, Buffer.concat([
    Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]),
    chunk('IHDR', ihdr),
    chunk('IDAT', deflateSync(raw, { level: 9 })),
    chunk('IEND', Buffer.alloc(0)),
  ]));
}
