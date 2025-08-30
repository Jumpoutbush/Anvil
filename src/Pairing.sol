// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

library Pairing {
    uint256 constant PRIME_Q =
        21888242871839275222246405745257275088548364400416034343698204186575808495617;

    struct G1Point { uint256 X; uint256 Y; }
    struct G2Point { uint256[2] X; uint256[2] Y; }

    function negate(G1Point memory p) internal pure returns (G1Point memory) {
        if (p.X == 0 && p.Y == 0) return G1Point(0, 0);
        return G1Point(p.X, PRIME_Q - (p.Y % PRIME_Q));
    }

    function isOnCurve(uint256 x, uint256 y) internal pure returns (bool) {
        uint256 left = mulmod(y, y, PRIME_Q);
        uint256 right = addmod(mulmod(x, mulmod(x, x, PRIME_Q), PRIME_Q), 3, PRIME_Q);
        return left == right;
    }

    // 配对检查，支持多个 G1 和 G2 对的配对运算
    function pairingCheck(Pairing.G1Point[] memory g1s, Pairing.G2Point[] memory g2s) internal view returns (bool) {
        require(g1s.length == g2s.length, "Pairing: arrays length mismatch");
        uint256 size = g1s.length;
        uint256 inputSize = size * 6;
        uint256[] memory input = new uint256[](inputSize);
        
        for (uint256 i = 0; i < size; i++) {
            input[i * 6 + 0] = g1s[i].X;
            input[i * 6 + 1] = g1s[i].Y;
            input[i * 6 + 2] = g2s[i].X[0];
            input[i * 6 + 3] = g2s[i].X[1];
            input[i * 6 + 4] = g2s[i].Y[0];
            input[i * 6 + 5] = g2s[i].Y[1];
        }

        uint256[1] memory out;
        bool success;
        
        assembly {
            success := staticcall(
                gas(),
                8, // Precompile address for pairing check
                add(input, 0x20),
                mul(inputSize, 0x20),
                out,
                0x20
            )
        }
        require(success, "Pairing: staticcall failed");
        return out[0] != 0;
    }

    // 获取 G1 生成元
    function getG1() internal pure returns (G1Point memory) {
        return G1Point(1, 2);
    }

    // 获取 G2 生成元
    function getG2() internal pure returns (G2Point memory) {
        return G2Point(
            [
                uint256(11559732032986387107991004021392285783925812861821192530917403151452391805634),
                uint256(10857046999023057135944570762232829481370756359578518086990519993285655852781)
            ],
            [
                uint256(4082367875863433681332203403145435568316851327593401208105741076214120093531),
                uint256(8495653923123431417604973247489272438418190587263600148770280649306958101930)
            ]
        );
    }
}
