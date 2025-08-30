// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import { Pairing } from "./Pairing.sol";

contract BLS {
    using Pairing for *;

    struct Signature {
        uint256 r;
        uint256 s;
    }

    // Verify the BLS signature
    function verifyBls(
        Pairing.G1Point memory H_m, // Hash of the message, as a G1 point (calculated OFF-CHAIN)
        Pairing.G2Point memory publicKey,
        Signature memory signature
    ) public view returns (bool) {
        Pairing.G1Point memory sig = Pairing.G1Point(signature.r, signature.s);

        // 配对验证：e(sig, G2) == e(-H(m), pubKey)
        Pairing.G1Point[] memory g1s = new Pairing.G1Point[](2);
        Pairing.G2Point[] memory g2s = new Pairing.G2Point[](2);

        // First pair: (signature, G2)
        g1s[0] = sig;
        g2s[0] = Pairing.getG2();

        // Second pair: (-H_m, publicKey)
        g1s[1] = Pairing.negate(H_m);
        g2s[1] = publicKey;

        // Run the pairing check and return the result
        return Pairing.pairingCheck(g1s, g2s);
    }

    // 公钥生成函数
    function generatePublicKey(uint256 privateKey) public pure returns (Pairing.G2Point memory) {
        Pairing.G2Point memory p2 = Pairing.getG2();
        return Pairing.G2Point(
            [p2.X[0] * privateKey, p2.X[1] * privateKey],
            [p2.Y[0] * privateKey, p2.Y[1] * privateKey]
        );
    }

    // 获取 G2 生成元
    function getG2Generator() public pure returns (Pairing.G2Point memory) {
        return Pairing.getG2();
    }
}
