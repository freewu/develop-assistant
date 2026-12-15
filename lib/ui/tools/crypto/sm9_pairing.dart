// SM9 双线性对（R-ate pairing）纯 Dart 实现。
//
// 曲线与塔结构对齐 GmSSL v3.2.0 的 sm9_z256 实现，保证配对值与标准/参考实现一致：
//   Fp2  = Fp[u]/(u^2 + 2)
//   Fp4  = Fp2[v]/(v^2 - u)
//   Fp12 = Fp4[w]/(w^3 - v)
//   E(Fp):  y^2 = x^3 + 5
//   E'(Fp2): y^2 = x^3 + 5u
import 'dart:typed_data';

final BigInt _p = BigInt.parse(
  'b640000002a3a6f1d603ab4ff58ec74521f2934b1a7aeedbe56f9b27e351457d',
  radix: 16,
);
final BigInt _n = BigInt.parse(
  'b640000002a3a6f1d603ab4ff58ec74449f2934b18ea8beee56ee19cd69ecf25',
  radix: 16,
);

/// 域特征 p。
BigInt get sm9FieldPrime => _p;

/// 曲线阶 n。
BigInt get sm9GroupOrder => _n;

final BigInt _zero = BigInt.zero;
final BigInt _one = BigInt.one;
final BigInt _two = BigInt.two;

BigInt _fadd(BigInt a, BigInt b) {
  final r = a + b;
  return r >= _p ? r - _p : r;
}

BigInt _fsub(BigInt a, BigInt b) => a >= b ? a - b : a - b + _p;

BigInt _fmul(BigInt a, BigInt b) => (a * b) % _p;

BigInt _fsqr(BigInt a) => (a * a) % _p;

BigInt _fneg(BigInt a) => a == _zero ? _zero : _p - a;

BigInt _fdbl(BigInt a) => _fadd(a, a);

BigInt _fhaf(BigInt a) => a.isEven ? a >> 1 : (a + _p) >> 1;

BigInt _finv(BigInt a) => a.modPow(_p - _two, _p);

/// Fp 上的点（仿射坐标），属于 G1。
class Sm9Point {
  Sm9Point(this.x, this.y);

  final BigInt x;
  final BigInt y;

  bool get isInfinity => x == _zero && y == _zero;

  static final Sm9Point infinity = Sm9Point(_zero, _zero);

  bool isOnCurve() {
    if (isInfinity) return true;
    final lhs = _fsqr(y);
    final rhs = _fadd(_fmul(_fsqr(x), x), BigInt.from(5));
    return lhs == rhs;
  }

  Sm9Point operator +(Sm9Point o) {
    if (isInfinity) return o;
    if (o.isInfinity) return this;
    if (x == o.x) {
      if (_fadd(y, o.y) == _zero) return infinity;
      return doublePoint();
    }
    final l = _fmul(_fsub(o.y, y), _finv(_fsub(o.x, x)));
    final x3 = _fsub(_fsub(_fmul(l, l), x), o.x);
    final y3 = _fsub(_fmul(l, _fsub(x, x3)), y);
    return Sm9Point(x3, y3);
  }

  Sm9Point doublePoint() {
    if (isInfinity || y == _zero) return infinity;
    final x2 = _fsqr(x);
    final l = _fmul(_fadd(_fdbl(x2), x2), _finv(_fdbl(y)));
    final x3 = _fsub(_fmul(l, l), _fdbl(x));
    final y3 = _fsub(_fmul(l, _fsub(x, x3)), y);
    return Sm9Point(x3, y3);
  }

  Sm9Point operator -() => isInfinity ? this : Sm9Point(x, _fneg(y));

  Sm9Point mul(BigInt k) {
    var result = infinity;
    var addend = this;
    var e = k;
    while (e > _zero) {
      if (e.isOdd) result = result + addend;
      addend = addend.doublePoint();
      e = e >> 1;
    }
    return result;
  }
}

/// Fp2 = Fp[u]/(u^2 + 2)，元素写作 a + b·u。
class Fp2 {
  const Fp2(this.a, this.b);

  final BigInt a;
  final BigInt b;

  static final Fp2 zero = Fp2(_zero, _zero);
  static final Fp2 one = Fp2(_one, _zero);

  bool get isZero => a == _zero && b == _zero;

  bool isOne() => a == _one && b == _zero;

  Fp2 operator +(Fp2 o) => Fp2(_fadd(a, o.a), _fadd(b, o.b));
  Fp2 operator -(Fp2 o) => Fp2(_fsub(a, o.a), _fsub(b, o.b));
  Fp2 operator -() => Fp2(_fneg(a), _fneg(b));

  Fp2 dbl() => Fp2(_fdbl(a), _fdbl(b));
  Fp2 tri() => Fp2(_fadd(_fdbl(a), a), _fadd(_fdbl(b), b));
  Fp2 haf() => Fp2(_fhaf(a), _fhaf(b));

  Fp2 operator *(Fp2 o) {
    final a0 = _fmul(a, o.a);
    final b1 = _fmul(b, o.b);
    return Fp2(_fsub(a0, _fdbl(b1)), _fadd(_fmul(a, o.b), _fmul(b, o.a)));
  }

  Fp2 sqr() {
    final aa = _fmul(a, a);
    final bb = _fmul(b, b);
    return Fp2(_fsub(aa, _fdbl(bb)), _fdbl(_fmul(a, b)));
  }

  Fp2 mulFp(BigInt k) => Fp2(_fmul(a, k), _fmul(b, k));

  /// 乘以 u：u(a + b·u) = -2b + a·u。
  Fp2 mulU() => Fp2(_fneg(_fdbl(b)), a);

  Fp2 conj() => Fp2(a, _fneg(b));

  Fp2 neg() => Fp2(_fneg(a), _fneg(b));

  Fp2 inv() {
    final d = _fadd(_fmul(a, a), _fdbl(_fmul(b, b)));
    final di = _finv(d);
    return Fp2(_fmul(a, di), _fneg(_fmul(b, di)));
  }

  Fp2 frobenius() => conj();

  @override
  bool operator ==(Object other) =>
      other is Fp2 && other.a == a && other.b == b;

  @override
  int get hashCode => Object.hash(a, b);

  @override
  String toString() => 'Fp2(${a.toRadixString(16)}, ${b.toRadixString(16)})';
}

/// Fp4 = Fp2[v]/(v^2 - u)，元素写作 a0 + a1·v。
class Fp4 {
  const Fp4(this.a0, this.a1);

  final Fp2 a0;
  final Fp2 a1;

  static final Fp4 zero = Fp4(Fp2.zero, Fp2.zero);
  static final Fp4 one = Fp4(Fp2.one, Fp2.zero);

  bool get isZero => a0.isZero && a1.isZero;

  Fp4 operator +(Fp4 o) => Fp4(a0 + o.a0, a1 + o.a1);
  Fp4 operator -(Fp4 o) => Fp4(a0 - o.a0, a1 - o.a1);
  Fp4 operator -() => Fp4(-a0, -a1);

  Fp4 dbl() => Fp4(a0.dbl(), a1.dbl());
  Fp4 haf() => Fp4(a0.haf(), a1.haf());
  Fp4 mulFp(BigInt k) => Fp4(a0.mulFp(k), a1.mulFp(k));

  Fp4 operator *(Fp4 o) {
    final t = a1 * o.a1;
    return Fp4(a0 * o.a0 + t.mulU(), a0 * o.a1 + a1 * o.a0);
  }

  Fp4 sqr() {
    final t = a1.sqr();
    return Fp4(a0.sqr() + t.mulU(), (a0 * a1).dbl());
  }

  /// (a0 + a1·v) * v = a1·u + a0·v。
  Fp4 mulV() => Fp4(a1.mulU(), a0);

  /// 乘积再乘 v。
  Fp4 mulVOf(Fp4 o) {
    final r0 = (a0 * o.a1).mulU() + (a1 * o.a0).mulU();
    final r1 = a0 * o.a0 + (a1 * o.a1).mulU();
    return Fp4(r0, r1);
  }

  Fp4 sqrV() => mulVOf(this);

  /// 共轭（v -> -v）。
  Fp4 conjugate() => Fp4(a0, -a1);

  Fp4 inv() {
    final k = _fsqInv(a1.sqr().mulU() - a0.sqr());
    return Fp4(-(a0 * k), a1 * k);
  }

  Fp4 frobenius() => Fp4(a0.conj(), (a1.conj()).mulFp(_beta));

  Fp4 frobenius3() => Fp4(a0.conj(), -((a1.conj()).mulFp(_beta)));

  @override
  bool operator ==(Object other) =>
      other is Fp4 && other.a0 == a0 && other.a1 == a1;

  @override
  int get hashCode => Object.hash(a0, a1);
}

Fp2 _fsqInv(Fp2 v) => v.inv();

/// Fp12 = Fp4[w]/(w^3 - v)，元素写作 a0 + a1·w + a2·w^2。
class Fp12 {
  const Fp12(this.a0, this.a1, this.a2);

  final Fp4 a0;
  final Fp4 a1;
  final Fp4 a2;

  static final Fp12 zero = Fp12(Fp4.zero, Fp4.zero, Fp4.zero);
  static final Fp12 one = Fp12(Fp4.one, Fp4.zero, Fp4.zero);

  bool get isZero => a0.isZero && a1.isZero && a2.isZero;
  bool get isOne => a0 == Fp4.one && a1.isZero && a2.isZero;

  Fp12 operator +(Fp12 o) => Fp12(a0 + o.a0, a1 + o.a1, a2 + o.a2);
  Fp12 operator -(Fp12 o) => Fp12(a0 - o.a0, a1 - o.a1, a2 - o.a2);

  Fp12 operator *(Fp12 o) {
    final m0 = a0 * o.a0;
    final m1 = a1 * o.a1;
    final m2 = a2 * o.a2;
    final t = (a1 + a2) * (o.a1 + o.a2) - m1 - m2;
    final r0 = t.mulV() + m0;
    final r2 = (a0 + a2) * (o.a0 + o.a2) - m0 - m2 + m1;
    final r1 = (a0 + a1) * (o.a0 + o.a1) - m0 - m1 + m2.mulV();
    return Fp12(r0, r1, r2);
  }

  Fp12 sqr() => this * this;

  Fp12 inv() {
    if (a2.isZero) {
      var k = a0.sqr() * a0 + a1.sqrV() * a1;
      k = k.inv();
      final r2 = a1.sqr() * k;
      final r1 = -(a0 * a1 * k);
      final r0 = a0.sqr() * k;
      return Fp12(r0, r1, r2);
    }
    final t0 = a1.sqr() - a0 * a2;
    final t1 = a0 * a1 - a2.sqrV();
    final t2 = a0.sqr() - (a1 * a2).mulV();
    final t3 = (t1.sqr() - t0 * t2).inv() * a2;
    return Fp12(t2 * t3, -(t1 * t3), t0 * t3);
  }

  Fp12 pow(BigInt k) {
    var r = one;
    var base = this;
    var e = k;
    while (e > _zero) {
      if (e.isOdd) r = r * base;
      base = base.sqr();
      e = e >> 1;
    }
    return r;
  }

  Fp12 frobenius() {
    // x = xa + xb·w + xc·w^2，分别乘 alpha。
    final ra = Fp4(a0.a0.conj(), (a0.a1.conj()).mulFp(_alpha3));
    final rb = Fp4(
      (a1.a0.conj()).mulFp(_alpha1),
      (a1.a1.conj()).mulFp(_alpha4),
    );
    final rc = Fp4(
      (a2.a0.conj()).mulFp(_alpha2),
      (a2.a1.conj()).mulFp(_alpha5),
    );
    return Fp12(ra, rb, rc);
  }

  Fp12 frobenius2() => Fp12(
    a0.conjugate(),
    (a1.conjugate()).mulFp(_alpha2),
    (a2.conjugate()).mulFp(_alpha4),
  );

  Fp12 frobenius3() => Fp12(
    Fp4(a0.a0.conj(), -((a0.a1.conj()).mulFp(_beta))),
    Fp4((a1.a0.conj()).mulFp(_beta), a1.a1.conj()),
    Fp4(-(a2.a0.conj()), (a2.a1.conj()).mulFp(_beta)),
  );

  Fp12 frobenius6() => Fp12(a0.conjugate(), -(a1.conjugate()), a2.conjugate());

  /// 输出 384 字节：先 w^2 分量，再 w^1，最后 w^0；每个 Fp4 先 v 系数；
  /// 每个 Fp2 先 u 系数（与 GmSSL `fp12_to_bytes` 一致）。
  Uint8List toBytes() {
    final out = Uint8List(384);
    var off = 0;
    for (final fp4 in [a2, a1, a0]) {
      for (final fp2 in [fp4.a1, fp4.a0]) {
        _writeFp(out, off, fp2.b);
        _writeFp(out, off + 32, fp2.a);
        off += 64;
      }
    }
    return out;
  }

  @override
  bool operator ==(Object other) =>
      other is Fp12 && other.a0 == a0 && other.a1 == a1 && other.a2 == a2;

  @override
  int get hashCode => Object.hash(a0, a1, a2);
}

void _writeFp(Uint8List out, int off, BigInt v) {
  var x = v;
  for (var i = 31; i >= 0; i--) {
    out[off + i] = (x & BigInt.from(0xff)).toInt();
    x = x >> 8;
  }
}

BigInt _readFp(Uint8List buf, int off) {
  var v = _zero;
  for (var i = 0; i < 32; i++) {
    v = (v << 8) | BigInt.from(buf[off + i]);
  }
  return v;
}

// ---------------------------------------------------------------------------
// 配对相关常量（与 GmSSL sm9_z256.c 一致）
// ---------------------------------------------------------------------------

final BigInt _beta = BigInt.parse(
  '6c648de5dc0a3f2cf55acc93ee0baf159f9d411806dc5177f5b21fd3da24d011',
  radix: 16,
);
final BigInt _alpha1 = BigInt.parse(
  '3f23ea58e5720bdb843c6cfa9c08674947c5c86e0ddd04eda91d8354377b698b',
  radix: 16,
);
final BigInt _alpha2 = BigInt.parse(
  'f300000002a3a6f2780272354f8b78f4d5fc11967be65334',
  radix: 16,
);
final BigInt _alpha3 = _beta;
final BigInt _alpha4 = BigInt.parse(
  'f300000002a3a6f2780272354f8b78f4d5fc11967be65333',
  radix: 16,
);
final BigInt _alpha5 = BigInt.parse(
  '2d40a38cf6983351711e5f99520347cc57d778a9f8ff4c8a4c949c7fa2a96686',
  radix: 16,
);

/// 6t + 2（BN 曲线的最优 ate 参数）的分解常数。
final BigInt _ateA2 = BigInt.parse(
  'd8000000019062ed0000b98b0cb27659',
  radix: 16,
);
final BigInt _ateA3 = BigInt.parse('2400000000215d941', radix: 16);

/// Miller 循环使用的带符号二进制串：'0' 加倍，'1' 加 Q，'2' 减 Q。
const String _abits =
    '00100000000000000000000000000000000000010000101100020200101000020';

/// G1 生成元 P1（y^2 = x^3 + 5）。
final Sm9Point sm9P1 = Sm9Point(
  BigInt.parse(
    '93de051d62bf718ff5ed0704487d01d6e1e4086909dc3280e8c4e4817c66dddd',
    radix: 16,
  ),
  BigInt.parse(
    '21fe8dda4f21e607631065125c395bbc1c1c00cbfa6024350c464cd70a3ea616',
    radix: 16,
  ),
);

/// G2 生成元 P2（y^2 = x^3 + 5u，扭曲线）。
final G2Point sm9P2 = G2Point.affine(
  Fp2(
    BigInt.parse(
      '3722755292130b08d2aab97fd34ec120ee265948d19c17abf9b7213baf82d65b',
      radix: 16,
    ),
    BigInt.parse(
      '85aef3d078640c98597b6027b441a01ff1dd2c190f5e93c454806c11d8806141',
      radix: 16,
    ),
  ),
  Fp2(
    BigInt.parse(
      'a7cf28d519be3da65f3170153d278ff247efba98a71a08116215bba5c999a7c7',
      radix: 16,
    ),
    BigInt.parse(
      '17509b092e845c1266ba0d262cbee6ed0736a96fa347c8bd856dc76b84ebeb96',
      radix: 16,
    ),
  ),
);

/// 扭曲线 y^2 = x^3 + 5u 上的点（Jacobian 坐标）。
class G2Point {
  G2Point(this.x, this.y, this.z);

  G2Point.affine(this.x, this.y) : z = Fp2.one;

  factory G2Point.infinity() => G2Point(Fp2.one, Fp2.one, Fp2.zero);

  final Fp2 x;
  final Fp2 y;
  final Fp2 z;

  bool get isInfinity => z.isZero;

  G2Point neg() => G2Point(x, -y, z);

  G2Point dbl() {
    if (isInfinity) return this;
    final t2 = x.sqr().tri();
    final y3a = y.dbl();
    final z3 = y3a * z;
    final y3b = y3a.sqr();
    final t3 = y3b * x;
    final y3c = y3b.sqr().haf();
    final x3 = t2.sqr() - t3.dbl();
    final t1 = (t3 - x3) * t2;
    final y3 = t1 - y3c;
    return G2Point(x3, y3, z3);
  }

  G2Point add(G2Point o) {
    if (o.isInfinity) return this;
    if (isInfinity) return o;
    final t1a = z.sqr();
    final t2a = t1a * z;
    final t1 = t1a * o.x - x;
    final t2 = t2a * o.y - y;
    if (t1.isZero) {
      if (t2.isZero) return o.dbl();
      return G2Point.infinity();
    }
    final z3 = z * t1;
    final t3a = t1.sqr();
    final t4a = t3a * t1;
    final t3b = t3a * x;
    final t1b = t3b.dbl();
    final x3 = t2.sqr() - t1b - t4a;
    final t3c = (t3b - x3) * t2;
    final t4b = t4a * y;
    final y3 = t3c - t4b;
    return G2Point(x3, y3, z3);
  }

  G2Point addFull(G2Point o) {
    if (o.isInfinity) return this;
    if (isInfinity) return o;
    final t1a = z.sqr();
    final t2a = o.z.sqr();
    final t3a = o.x * t1a;
    final t4a = x * t2a;
    final t5a = t3a + t4a;
    final t3b = t3a - t4a;
    final t1b = (t1a * z) * o.y;
    final t2b = (t2a * o.z) * y;
    final t6a = t1b + t2b;
    final t1c = t1b - t2b;
    if (t1c.isZero && t3b.isZero) return dbl();
    if (t1c.isZero && t6a.isZero) return G2Point.infinity();
    final t6b = t1c.sqr();
    final t7 = (t3b * z) * o.z;
    final t8 = t3b.sqr();
    final t5b = t5a * t8;
    final t3c = t3b * t8;
    final t4b = t4a * t8;
    final t6c = t6b - t5b;
    final t4c = t4b - t6c;
    final t1d = t1c * t4c;
    final t2c = t2b * t3c;
    final y3 = t1d - t2c;
    return G2Point(t6c, y3, t7);
  }

  G2Point mul(BigInt k) {
    var r = G2Point.infinity();
    var a = this;
    var e = k;
    while (e > _zero) {
      if (e.isOdd) r = r.addFull(a);
      a = a.dbl();
      e = e >> 1;
    }
    return r;
  }

  /// Frobenius 映射 π1：(x,y,z) -> (x^q, y^q, z^q*c)。
  G2Point pi1() => G2Point(x.conj(), y.conj(), (z.conj()).mulFp(_alpha1));

  /// Frobenius 映射 π2：(x,y,z) -> (x, y, z*c)。
  G2Point pi2() => G2Point(x, y, z.mulFp(_alpha2));

  G2Point negPi2() => G2Point(x, y, -(z.mulFp(_alpha2)));

  /// 仿射坐标 (x/z^2, y/z^3)。
  (Fp2, Fp2) toAffine() {
    final zi = z.inv();
    final zi2 = zi.sqr();
    final zi3 = zi2 * zi;
    return (x * zi2, y * zi3);
  }

  /// 129 字节未压缩编码：0x04 || fp2(x) || fp2(y)。
  Uint8List toUncompressed() {
    final (ax, ay) = toAffine();
    final out = Uint8List(129);
    out[0] = 0x04;
    _writeFp2(out, 1, ax);
    _writeFp2(out, 65, ay);
    return out;
  }

  /// 校验是否在扭曲线 y^2 = x^3 + 5u 上。
  bool isOnCurve() {
    if (isInfinity) return true;
    if (!z.isOne()) {
      final (ax, ay) = toAffine();
      return ay.sqr() == ax.sqr() * ax + Fp2(_zero, BigInt.from(5));
    }
    return y.sqr() == x.sqr() * x + Fp2(_zero, BigInt.from(5));
  }

  static G2Point fromAffineBytes(Fp2 x, Fp2 y) => G2Point.affine(x, y);

  static G2Point? fromUncompressed(Uint8List buf, [int off = 0]) {
    if (buf.length - off < 129 || buf[off] != 0x04) return null;
    final x = _readFp2(buf, off + 1);
    final y = _readFp2(buf, off + 65);
    if (x == null || y == null) return null;
    return G2Point.affine(x, y);
  }
}

void _writeFp2(Uint8List out, int off, Fp2 v) {
  _writeFp(out, off, v.b);
  _writeFp(out, off + 32, v.a);
}

Fp2? _readFp2(Uint8List buf, int off) {
  final b = _readFp(buf, off);
  final a = _readFp(buf, off + 32);
  if (a >= _p || b >= _p) return null;
  return Fp2(a, b);
}

/// 把 G1 点编码成 65 字节未压缩形式。
Uint8List sm9PointToBytes(Sm9Point p) {
  final out = Uint8List(65);
  out[0] = 0x04;
  _writeFp(out, 1, p.x);
  _writeFp(out, 33, p.y);
  return out;
}

/// 从字节解析 G1 点（接受 65 字节未压缩或 64 字节裸坐标）。
Sm9Point? sm9PointFromBytes(Uint8List buf) {
  var off = 0;
  if (buf.length == 65) {
    if (buf[0] != 0x04) return null;
    off = 1;
  } else if (buf.length != 64) {
    return null;
  }
  final x = _readFp(buf, off);
  final y = _readFp(buf, off + 32);
  if (x >= _p || y >= _p) return null;
  return Sm9Point(x, y);
}

/// 线函数 l = l0 + l1·w^2 + l2·w^3 作为 Fp12 元素。
Fp12 _lineFp12(Fp2 l0, Fp2 l1, Fp2 l2) =>
    Fp12(Fp4(l0, l2), Fp4.zero, Fp4(l1, Fp2.zero));

/// 倍点切线求值：返回 (2P, lw0, lw1, lw2)，对应 GmSSL `eval_g_tangent`。
(G2Point, Fp2, Fp2, Fp2) _evalGTangent(G2Point p, BigInt qx, BigInt qy) {
  final t1 = p.z.sqr();
  var a = p.x.sqr();
  var b = p.y.sqr();
  var c = b.sqr();
  var d = (p.x + b).sqr() - a - c;
  d = d.dbl();
  final z3 = ((p.y + p.z).sqr()) - b - t1;
  var lw0 = b.dbl().dbl() + a;
  a = a.tri();
  b = a.sqr();
  final x3 = b - d.dbl();
  lw0 = lw0 + b;
  var y3 = (d - x3) * a;
  c = c.dbl().dbl().dbl();
  y3 = y3 - c;
  var lw2 = (z3 * t1).dbl();
  var lw1 = (a * t1).dbl();
  lw1 = -lw1;
  final a2 = (p.x + a).sqr();
  lw0 = a2 - lw0;
  lw1 = lw1.mulFp(qx);
  lw2 = lw2.mulFp(qy);
  return (G2Point(x3, y3, z3), lw0, lw1, lw2);
}

/// 由 (点, 仿射 G1 点) 预计算 5 个系数。
List<Fp2> _precompute(G2Point q, BigInt qx, BigInt qy) {
  final p0 = q.y.sqr();
  final p4 = (q.x * q.z).dbl();
  final p1 = q.z.sqr() * q.z;
  final p2 = p1.mulFp(qy).dbl();
  var p3 = p1.mulFp(qx).dbl();
  p3 = -p3;
  return [p0, p1, p2, p3, p4];
}

/// 混合点线函数：返回 (P+T, lw0, lw1, lw2)，对应 GmSSL `eval_g_line`。
(G2Point, Fp2, Fp2, Fp2) _evalGLine(G2Point p, G2Point t, List<Fp2> pre) {
  final t1a = p.z.sqr();
  final t2a = t.z.sqr();
  final z3 = (p.z + t.z).sqr() - t1a - t2a;
  var a = p.x * t2a;
  var b = t.x * t1a;
  var c = (p.y * pre[1]).dbl();
  var d = ((t.y + p.z).sqr() - pre[0] - t1a) * t1a;
  b = b - a;
  final z3b = z3 * b;
  var t1 = (b.dbl()).sqr();
  var x3 = b * t1;
  var y3 = c * x3;
  a = a * t1;
  final b2 = d - c;
  final t2 = a.dbl();
  x3 = b2.sqr() - (x3 + t2);
  final t2b = (a - x3) * b2;
  y3 = t2b - y3;
  final lw2 = z3b * pre[2];
  final lw1 = b2 * pre[3];
  final bpre = b2 * pre[4];
  final lw0 = bpre - (t.y * z3b).dbl();
  return (G2Point(x3, y3, z3b), lw0, lw1, lw2);
}

/// 不带预计算的线函数，对应 GmSSL `eval_g_line_no_pre`。
(G2Point, Fp2, Fp2, Fp2) _evalGLineNoPre(
  G2Point p,
  G2Point t,
  BigInt qx,
  BigInt qy,
) {
  return _evalGLine(p, t, _precompute(t, qx, qy));
}

Fp12 _finalExponentHardPart(Fp12 f) {
  var t0 = f.pow(_ateA3).inv();
  var t1 = t0.frobenius();
  t1 = t0 * t1;
  t0 = t0 * t1;
  var t2 = f.frobenius();
  var t3 = (t2 * f).pow(BigInt.from(9));
  t0 = t0 * t3;
  t3 = f.sqr().sqr();
  t0 = t0 * t3;
  t2 = t2.sqr() * t1;
  t1 = f.frobenius2() * t2;
  t2 = t1.pow(_ateA2);
  t0 = t2 * t0;
  t1 = f.frobenius3() * t0;
  return t1;
}

/// 最终幂运算：f^((p^12 - 1)/n)。
Fp12 _finalExponent(Fp12 f) {
  var t0 = f.frobenius6() * f.inv();
  t0 = t0 * t0.frobenius2();
  return _finalExponentHardPart(t0);
}

/// SM9 的 R-ate 双线性对 e(Q, P)，Q ∈ G2，P ∈ G1。
Fp12 sm9Pairing(G2Point q, Sm9Point p) {
  if (p.isInfinity || q.isInfinity) return Fp12.one;
  final qx = p.x;
  final qy = p.y;
  var t = q;
  final negQ = q.neg();
  final pre = _precompute(q, qx, qy);

  var r = Fp12.one;
  for (var i = 0; i < _abits.length; i++) {
    r = r.sqr();
    final tg = _evalGTangent(t, qx, qy);
    t = tg.$1;
    r = r * _lineFp12(tg.$2, tg.$3, tg.$4);

    final c = _abits[i];
    if (c == '1') {
      final ln = _evalGLine(t, q, pre);
      t = ln.$1;
      r = r * _lineFp12(ln.$2, ln.$3, ln.$4);
    } else if (c == '2') {
      final ln = _evalGLine(t, negQ, pre);
      t = ln.$1;
      r = r * _lineFp12(ln.$2, ln.$3, ln.$4);
    }
  }

  final q1 = q.pi1();
  final q2 = q.negPi2();
  final ln1 = _evalGLineNoPre(t, q1, qx, qy);
  t = ln1.$1;
  r = r * _lineFp12(ln1.$2, ln1.$3, ln1.$4);
  final ln2 = _evalGLineNoPre(t, q2, qx, qy);
  t = ln2.$1;
  r = r * _lineFp12(ln2.$2, ln2.$3, ln2.$4);

  return _finalExponent(r);
}
