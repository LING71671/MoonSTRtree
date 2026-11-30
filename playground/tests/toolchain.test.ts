import { expect, test } from "bun:test";
import { requireMoonBit1 } from "../scripts/moon-toolchain.mjs";

test("compiler gate accepts the tested RC and final 1.0 releases", () => {
  for (const version of [
    "v1.0.0-rc1+3c0520448 (2026-11-26)",
    "v1.0.0-rc2+abcdef (2026-12-01)",
    "v1.0.0-rc.2",
    "v1.0.0+abcdef",
    "v1.0.1",
    "v1.1.0",
    "v2.0.0",
  ]) expect(() => requireMoonBit1(version)).not.toThrow();
});

test("compiler gate rejects pre-1.0 compilers and earlier prereleases", () => {
  for (const version of ["v0.10.18+6c83a7f62", "v0.10.20+65efd5b93", "v0.99.0", "v1.0.0-alpha1", "v1.0.0-beta1", "v1.0.0-rc0"]) {
    expect(() => requireMoonBit1(version)).toThrow("1.0.0-rc1 or newer");
  }
  expect(() => requireMoonBit1("unrecognized compiler output")).toThrow("Cannot parse moonc version");
});
