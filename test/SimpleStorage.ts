import { expect } from "chai";
import { network } from "hardhat";

describe("SimpleStorage", function () {
  let ethers: Awaited<ReturnType<typeof network.connect>>["ethers"];
  let owner: any;
  let other: any;
  let simpleStorage: any;

  beforeEach(async function () {
    // Connect once before each test
    ({ ethers } = await network.connect());
    [owner, other] = await ethers.getSigners();

    const SimpleStorage = await ethers.getContractFactory("SimpleStorage", owner);
    simpleStorage = await SimpleStorage.deploy();
    await simpleStorage.waitForDeployment();
  });

  it("should set the deployer as the owner", async function () {
    expect(await simpleStorage.owner()).to.equal(owner.address);
  });

  it("should have zero initial values", async function () {
    expect(await simpleStorage.getValueCount(owner.getAddress())).to.equal(0n); //n is used for bigint literals
    expect((await simpleStorage.getValues(owner.getAddress())).length).to.equal(0);
  });

  it("should update value correctly", async function () {
    await simpleStorage.updateValue(0, 42);
    const values = await simpleStorage.getValues(owner.getAddress());
    expect(values[0]).to.equal(42n);
    expect(await simpleStorage.getValueCount(owner.getAddress())).to.equal(1n);
  });

  it("should update existing index", async function () {
    await simpleStorage.updateValue(0, 42);
    await simpleStorage.updateValue(0, 100);
    const values = await simpleStorage.getValues(owner.getAddress());
    expect(values[0]).to.equal(100n);
    expect(await simpleStorage.getValueCount(owner.getAddress())).to.equal(1n);
  });

  it("should restrict update to owner", async function () {
    await expect(simpleStorage.connect(other).updateValue(0, 100))
      .to.be.revertedWith("Only owner can call this function");
  });

  it("should emit ValueUpdated event", async function () {
    await expect(simpleStorage.updateValue(0, 42))
      .to.emit(simpleStorage, "ValueUpdated")
      .withArgs(owner.getAddress(), 42n, 0n);
  });

  it("should handle multiple updates and retrieve correct values", async function () {
    await simpleStorage.updateValue(0, 42);
    await simpleStorage.updateValue(1, 200);
    const values = await simpleStorage.getValues(owner.getAddress());
    expect(values.length).to.equal(2);
    expect(values[0]).to.equal(42n);
    expect(values[1]).to.equal(200n);
    expect(await simpleStorage.getValueCount(owner.getAddress())).to.equal(2n);
  });
});