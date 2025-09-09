// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

contract SimpleStorage {
  //address of the contract owner
  address public owner;

  //public mapping to store a dynamic array of uint256 values for each address
  //userValues generates a getter function - userValues(address)
  mapping (address => uint256[] value) public userValues;

  //event emits to log every uint256 on chain
  //address indexed for efficient filtering in event logs
  //2nd params - value to be added
  //3rd params - location in the array where the value was added
  event ValueUpdated (address indexed user, uint256 value, uint256 index);

  //constructor to set the deployer as the owner
  constructor() {
    owner = msg.sender;
  }

  //modifier to restrict functions to the owner only
  modifier onlyOwner() {
    require(msg.sender == owner, "Only owner can call this function");
    _; //function that calls modifer is executed only if it asserts the require statement
  }

  //store value to address
  //add/update value based on specified index
  function updateValue (uint256 _index, uint256 _value) public onlyOwner() {
    require(_value > 0, "Value must be postive");
    if(_index >= userValues[msg.sender].length) {
      //Add if index is OOB
      userValues[msg.sender].push(_value);
      emit ValueUpdated(msg.sender, _value, userValues[msg.sender].length - 1);
    } else {
      //Update if index is within user current array length
      userValues[msg.sender][_index] = _value;
      emit ValueUpdated(msg.sender, _value, _index);
    }
  }

  //get values from user address
  function getValues (address _user) public view returns (uint256[] memory) {
    return userValues[_user];
  }

  //get amount of values from user address
  function getValueCount(address _user) public view returns (uint256) {
    return userValues[_user].length;
  }
}
