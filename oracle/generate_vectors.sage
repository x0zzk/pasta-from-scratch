import json
set_random_seed(0x5041535441)

# Pallas base field / Vesta scalar field 
p = 0x40000000000000000000000000000000224698fc094cf91b992d30ed00000001
# Vesta base field / Pallas scalar field
q = 0x40000000000000000000000000000000224698fc0994a8dd8c46eb2100000001

assert p.is_prime(proof=True)
assert q.is_prime(proof=True)
assert p.nbits() == 255
assert q.nbits() == 255

def build_curve_vectors(m, order):

# Test for 2-adicity & mod 3:
    assert (m - 1).valuation(2) == 32

    assert m % 3 == 1

# Field 

    F = GF(m)

#  Elliptic Curve 

    E = EllipticCurve(F, [0, 5])

    G = E(-1, 2)

    assert not G.is_zero()
    assert order * G == E(0)

    assert not F(5).is_square()

    R.<x> = F[]

    assert (x^3 + 5).roots() == []
    
    def hex64(x): 
        return f"{int(x):064x}"

    def hex16(x):
        return f"{int(x):016x}"

    def point_to_json(P):
        if P.is_zero():
            None
        else:
            {"x": hex64(P[0]), "y": hex64(P[1])}
    
    mont_R = 2^256

    mont_r = mont_R % m
    mont_r2 = (mont_R^2) % m
    mont_inv = (-inverse_mod(m, 2^64)) % 2^64

    assert (m * mont_inv) % 2^64 == 2^64 - 1

    zeta = F.multiplicative_generator()^((m - 1) // 3)

    assert zeta != 1
    assert zeta^3 == 1

    params = {
        "modulus": hex64(m),
        "mont_r": hex64(mont_r),
        "mont_r2": hex64(mont_r2),
        "mont_inv": hex16(mont_inv),
        "zeta": hex64(zeta),
        "generator": point_to_json(G),
    }



    field_pairs = [
        (F(0),F(0)),
        (F(0), F(1)),
        (F(1), F(m - 1)),
        (F(m - 1), F(m - 1)),
        (F(5), F(2^64 - 1)),
        (F(2^64 - 1), F(2^128)),
        (F(m - 2), F(2^128)),
    ]

    for _ in range(10):
        field_pairs.append((F.random_element(), F.random_element()))

    field_cases = []
    for a,b in field_pairs:
        inv_a = None if a == 0 else hex64(~a)

        if not a.is_square():
            sqrt_a = None
        else:
            r = a.sqrt()
            if int(r) & 1:
                r = -r
            sqrt_a = hex64(r)
        

    
        field_cases.append({
            "a": hex64(a),
            "b": hex64(b),
            "add": hex64(a + b),
            "sub": hex64(a - b),
            "mul": hex64(a * b),
            "neg_a": hex64(-a),
            "sqr_a": hex64(a * a),
            "inv_a": inv_a,
            "sqrt_a": sqrt_a,
        })

    assert len(field_cases) == 17
    assert field_cases[0]["inv_a"] is None
    assert field_cases[4]["sqrt_a"] is None
   
    O = E(0)
    curve_pairs = [(O, O),
                  (G, O), (O, G), (G, G),
                  (G, -G)] 
    
    for _ in range(5):
        curve_pairs.append((ZZ.random_element(1, order) * G, ZZ.random_element(1, order) * G))

    additions = []
    for P,Q in curve_pairs:
        additions.append({
        "p": point_to_json(P),
        "q": point_to_json(Q),
        "sum": point_to_json(P + Q),
        "double_p": point_to_json(2 * P)
    })

    scalar_muls = [0, 1, 2, 3, order - 1, order]
    for _ in range(5):
        scalar_muls.append(ZZ.random_element(order))
    
    scalar_cases = []
    for k in scalar_muls:
        scalar_cases.append({
        "scalar": hex64(k),
        "result": point_to_json(k * G)
    })
    
    return {
        "params": params,
        "field_cases": field_cases,
        "curve_cases": {
            "additions": additions,
            "scalar_muls": scalar_cases,
        },
    }

output = {
    "pallas": build_curve_vectors(p,q),
    "vesta": build_curve_vectors(q,p),
}

with open("vectors/pasta_vectors.json", "w") as f:
    json.dump(output, f, indent=2)
