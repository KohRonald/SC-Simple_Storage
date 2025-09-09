// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {SimpleStorage} from "./SimpleStorage.sol";
import {Test} from "forge-std/Test.sol";

contract SimpleStorageTest is Test {
    SimpleStorage simpleStorage;
    address owner;
    address nonOwner = address(0x1);

    function setUp() public {
      simpleStorage = new SimpleStorage();
      owner = simpleStorage.owner();
    }

    function test_DeployerIsOwner() public view {
      assertEq(simpleStorage.owner(), owner);
    }

    function test_InitialValue() public view {
      assertEq(simpleStorage.getValueCount(owner), 0, "Initial array length should be 0");
      assertEq(simpleStorage.getValues(owner).length, 0, "Initial values array should be empty");
    }

    function test_UpdateValue() public {
      simpleStorage.updateValue(0, 42);
      uint256[] memory values = simpleStorage.getValues(owner);
      assertEq(values[0], 42, "Value at index 0 should be 42");
      assertEq(simpleStorage.getValueCount(owner), 1, "Array length should be 1");
    }

    function test_UpdateExistingIndex() public {
      simpleStorage.updateValue(0, 42);
      simpleStorage.updateValue(0, 100);
      uint256[] memory values = simpleStorage.getValues(owner);
      assertEq(values[0], 100, "Value at index 0 should be updated to 100");
      assertEq(simpleStorage.getValueCount(owner), 1, "Array length should remain 1");
    }

    function test_RestrictUpdateToOwner() public {
      vm.prank(nonOwner);
      vm.expectRevert("Only owner can call this function");
      simpleStorage.updateValue(0, 100);
    }

    function test_ValueUpdatedEvent() public {
      vm.expectEmit(true, false, false, true);
      emit SimpleStorage.ValueUpdated(owner, 42, 0);
      simpleStorage.updateValue(0, 42);
    }

    function testFuzz_UpdateValue(uint256 _value) public {
      vm.assume(_value > 0); // Skip invalid values
      simpleStorage.updateValue(0, _value);
      uint256[] memory values = simpleStorage.getValues(owner);
      assertEq(values[0], _value, "Value at index 0 should match input");
      assertEq(simpleStorage.getValueCount(owner), 1, "Array length should be 1");
    }
}