# pasta-from-scratch

From-scratch, zero-dependency Rust implementation of the Pasta elliptic curve cycle
(Pasta & Vesta), structured after `CompElliptic` and differentially tested against an
independent SageMath oracle.

## Status
- [x] M1: SageMath oracle & deterministic test vectors (`vectors/pasta_vectors.json`)
- [ ] M2: 4-limb Montgomery prime fields (`Fp`, `Fq`)
- [ ] M3: Affine Short Weierstrass group law (`y^2 = x^3 + 5`)
- [ ] M4: Inversion-free Jacobian coordinates & projection tests
- [ ] M5: 32-byte compressed encoding & j=0 endomorphism

## Verified Curve Invariants (M1)
`oracle/generate_vectors.sage` deterministically asserts for both Pallas and Vesta:
- `p`, `q` are proven 255-bit primes (`2^254 <= m < 2^255`, leaving bit 255 free).
- Exact 2-adicity `v_2(m - 1) == 32` and `m ≡ 1 (mod 3)`.
- 2-cycle prime orders: `q * G_pallas == O` and `p * G_vesta == O` for `G = (-1, 2)`.
- No points with `x = 0` (`5` is non-square) or `y = 0` (`x^3 + 5` has no roots).

## Test Vector Wire Format
- **Strings, not JSON numbers:** 255-bit values overflow IEEE-754 `f64` and `serde_json`
  primitive integers; quoting avoids pulling a bigint crate into test deserialization.
- **`hex64` / `hex16`:** Fixed-width lowercase big-endian hex (64 chars for 255-bit
  values, 16 chars for `mont_inv = -m^-1 mod 2^64`). Every 16 hex chars maps directly to
  one `u64` limb, reversed into little-endian limb order (`limbs[0]` = LSW) on load.
- **Partial/identity values:** `inv(0)`, `sqrt(non-residue)`, and `O` encode as `null`.

## Usage
```sh
sage oracle/generate_vectors.sage   # Regenerate deterministic vectors
cargo test                          # Run unit, vector, and property tests
