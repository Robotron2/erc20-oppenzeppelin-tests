// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

contract ManualToken {
    mapping(address => uint256) private sBalances;

    function name() public pure returns (string memory) {
        return "Manual Token";
    }

    function totalSupply() public pure returns (uint256) {
        return 100 ether; //100_000_000_000_000_000_000
    }

    function decimals() public pure returns (uint8) {
        return 18;
    }

    function balanceOf(address _owner) public view returns (uint256 _balance) {
        return sBalances[_owner];
    }

    function transfer(address _to, uint256 _amount) public returns (bool) {
        uint256 previousBalances = balanceOf(msg.sender) + balanceOf(_to);
        sBalances[msg.sender] = sBalances[msg.sender] - _amount;
        sBalances[_to] = sBalances[_to] + _amount;
        require(sBalances[msg.sender] + sBalances[_to] == previousBalances, "");
        return true;
    }
}
