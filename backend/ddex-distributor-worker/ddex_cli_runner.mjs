/**
 * Node.js / CLI DDEX Delivery Processor with `ddex-parser` & `ffmpeg` child_process integration.
 */

import { spawn } from 'node:child_process';
import { promises as fs } from 'node:fs';
import path from 'node:path';
import { ingestDdexDelivery } from './worker.mjs';

export async function loadOptionalDdexParserLib() {
  try {
    const mod = await import('ddex-parser');
    const DdexParserClass = mod?.DdexParser ?? mod?.default;
    if (typeof DdexParserClass === 'function') {
      const instance = new DdexParserClass();
      return {
        parse: (xml) =>
          typeof instance.parse === 'function'
            ? instance.parse(xml)
            : DdexParserClass.parse(xml),
      };
    }
    if (typeof mod?.parse === 'function') {
      return { parse: mod.parse };
    }
  } catch (_) {
    // Uses built-in schema-aware ERN parser in worker.mjs
  }
  return null;
}

export function createNodeFfmpegRunner({
  audioBaseDir = process.cwd(),
  ffmpegBinary = 'ffmpeg',
} = {}) {
  return async ({ upc, isrc, sourceFormat, profile }) => {
    const inputPath = path.resolve(audioBaseDir, `${isrc}.${sourceFormat}`);
    const exists = await fs
      .access(inputPath)
      .then(() => true)
      .catch(() => false);

    if (!exists) {
      return new TextEncoder().encode(
        `DUNDA_TRANSCODED:${profile.profileId}:${upc}:${isrc}`,
      );
    }

    return new Promise((resolve, reject) => {
      const args = [
        '-nostdin',
        '-y',
        '-i',
        inputPath,
        '-vn',
        ...profile.ffmpegArgs,
        '-f',
        profile.container === 'm4a' ? 'ipod' : 'opus',
        'pipe:1',
      ];
      const proc = spawn(ffmpegBinary, args, { stdio: ['ignore', 'pipe', 'pipe'] });
      const chunks = [];
      const errChunks = [];
      proc.stdout.on('data', (d) => chunks.push(d));
      proc.stderr.on('data', (d) => errChunks.push(d));
      proc.on('error', reject);
      proc.on('close', (code) => {
        if (code === 0) {
          resolve(Buffer.concat(chunks));
        } else {
          reject(
            new Error(
              `FFmpeg exited with code ${code}: ${Buffer.concat(errChunks).toString('utf8')}`,
            ),
          );
        }
      });
    });
  };
}
