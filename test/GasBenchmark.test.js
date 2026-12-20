const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("ERC-721 Gas Optimization Benchmark", function () {
  it("Compares gas usage between StandardNFT and GasOptimizedNFT", async function () {
    const [user] = await ethers.getSigners();
    const std = await (await ethers.getContractFactory("StandardNFT")).deploy();
    const opt = await (await ethers.getContractFactory("GasOptimizedNFT")).deploy();
    const price = ethers.parseEther("0.01");

    const rStd1 = await (await std.connect(user).mintBatch(1, { value: price })).wait();
    const rOpt1 = await (await opt.connect(user).mintBatch(1, { value: price })).wait();
    const rStd10 = await (await std.connect(user).mintBatch(10, { value: price * 10n })).wait();
    const rOpt10 = await (await opt.connect(user).mintBatch(10, { value: price * 10n })).wait();

    const s1 = Number(rStd1.gasUsed - rOpt1.gasUsed);
    const p1 = ((s1 / Number(rStd1.gasUsed)) * 100).toFixed(2);
    const s10 = Number(rStd10.gasUsed - rOpt10.gasUsed);
    const p10 = ((s10 / Number(rStd10.gasUsed)) * 100).toFixed(2);

    console.log("\n    === GAS BENCHMARK RESULTS ===");
    console.log(`    [1 NFT]   Standard: ${rStd1.gasUsed} | Optimized: ${rOpt1.gasUsed} | Saved: ${s1} gas (${p1}%)`);
    console.log(`    [10 NFTs] Standard: ${rStd10.gasUsed} | Optimized: ${rOpt10.gasUsed} | Saved: ${s10} gas (${p10}%)\n`);

    expect(rOpt1.gasUsed).to.be.lt(rStd1.gasUsed);
    expect(rOpt10.gasUsed).to.be.lt(rStd10.gasUsed);
  });
});