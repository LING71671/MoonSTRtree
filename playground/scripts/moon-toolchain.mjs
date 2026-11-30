import { existsSync, readFileSync } from "node:fs";
import { resolve, delimiter } from "node:path";
import { spawnSync } from "node:child_process";

export function requireMoonBit1(text) {
  const match = /^v?(\d+)\.(\d+)\.(\d+)(?:-([\da-z.-]+))?(?:\+[\da-z.-]+)?(?:\s|$)/i.exec(text);
  if (!match) throw new Error(`Cannot parse moonc version: ${text}`);
  const [major, minor, patch] = match.slice(1, 4).map(Number);
  const prerelease = match[4];
  const firstRelease = major === 1 && minor === 0 && patch === 0;
  if (major < 1 || (firstRelease && prerelease && !/^rc\.?[1-9]\d*$/.test(prerelease))) {
    throw new Error(`moonc 1.0.0-rc1 or newer is required; found ${text}`);
  }
}

export function moonToolchain(root) {
  const configuration = resolve(root, ".moon-toolchain.json");
  const local = existsSync(configuration) ? JSON.parse(readFileSync(configuration, "utf8")) : {};
  const home = process.env.MOON_HOME ?? local.home;
  const environment = home ? { ...process.env, MOON_HOME: home, PATH: resolve(home, "bin") + delimiter + process.env.PATH } : process.env;
  const suffix = process.platform === "win32" ? ".exe" : "";
  const moon = home ? resolve(home, "bin", `moon${suffix}`) : "moon";
  const moonc = home ? resolve(home, "bin", `moonc${suffix}`) : "moonc";
  const compiler = spawnSync(moonc, ["-v"], { env: environment, encoding: "utf8" });
  if (compiler.error) throw compiler.error;
  if (compiler.status !== 0) throw new Error(compiler.stderr || "moonc version check failed");
  const text = compiler.stdout.trim();
  requireMoonBit1(text);
  return { moon, compilerVersion: text, environment };
}
