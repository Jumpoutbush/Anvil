globalThis.crypto = crypto;
import 'dotenv/config';  // 加载 .env 配置
import { ethers } from 'ethers';
import { readFileSync } from 'fs';
import bls from '@chainsafe/bls';  // 修改为默认导入方式

// 从 .env 文件加载配置
const { RPC_URL, PRIVATE_KEY, BLS_ADDR } = process.env;

// 创建连接到本地节点的 provider 和 wallet
const provider = new ethers.JsonRpcProvider(RPC_URL);
const wallet = new ethers.Wallet(PRIVATE_KEY, provider);

// 读取编译后的 ABI 文件
const blsArtifact = JSON.parse(
  readFileSync(new URL('../out/BLS.sol/BLS.json', import.meta.url)) // 从编译文件加载 ABI
);
const abi = blsArtifact.abi;

const blsContract = new ethers.Contract(BLS_ADDR, abi, wallet);

async function main() {
    // 初始化 BLS 库（必须在使用前调用）
    await bls.init('herumi');  // 使用 herumi 实现

    // 1. 消息哈希
    const message = "hello anvil";  // 示例消息
    const messageHash = ethers.utils.keccak256(ethers.utils.toUtf8Bytes(message));
    console.log(`Message: ${message}`);
    console.log(`Message Hash: ${messageHash}`);

    // 2. 使用 @chainsafe/bls 进行 Hash-to-G1 计算（链下）
    const Hm = await hashMessageToG1(messageHash);
    console.log(`Hash to G1 (x, y):`, Hm);

    // 3. 使用签名生成函数
    const privateKey = bls.SecretKey.fromKeygen();  // 生成随机私钥
    const signature = privateKey.sign(Buffer.from(messageHash.slice(2), 'hex'));  // 生成签名
    console.log(`Generated Signature:`, signature.toHex());

    // 4. 验证签名
    const publicKey = privateKey.toPublicKey();
    const isValid = await blsContract.verifyBls(
        [Hm.X, Hm.Y],  // G1 点坐标
        [publicKey.toBytes()],  // 公钥字节
        signature.toBytes()  // 签名字节
    );
    console.log(`Is signature valid? ${isValid}`);
}

// 使用 @chainsafe/bls 计算 Hash-to-G1
async function hashMessageToG1(messageHash) {
    const point = bls.hashToG1(Buffer.from(messageHash.slice(2), 'hex'));
    return {
        X: point.x.toString(),
        Y: point.y.toString(),
    };
}

main().catch((e) => {
    console.error(e);
    process.exit(1);
});