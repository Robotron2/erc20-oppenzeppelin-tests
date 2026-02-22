// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {Test} from "forge-std/Test.sol";
import {DeployAutoToken} from "../script/DeployAutoToken.s.sol";
import {AutoToken} from "../src/AutoToken.sol";

contract AutoTokenTest is Test {
    AutoToken public autoToken;
    DeployAutoToken public deployer;

    address bob = makeAddr("bob");
    address alice = makeAddr("alice");

    uint256 public constant STARTING_BALANCE = 100 ether;

    // function setUp() public {
    //     deployer = new DeployAutoToken();
    //     autoToken = deployer.run();

    //     vm.prank(address(msg.sender));
    //     autoToken.transfer(bob, STARTING_BALANCE);
    // }

    function setUp() public {
        autoToken = new AutoToken(1000 ether);
    }

    function testBobBalance() public {
        autoToken.transfer(bob, STARTING_BALANCE);
        assertEq(autoToken.balanceOf(bob), STARTING_BALANCE);
    }

    function testAllowanceWorks() public {
        autoToken.transfer(bob, 1000); // fund Bob

        uint256 initialAllowance = 1000;

        vm.prank(bob);
        autoToken.approve(alice, initialAllowance);

        uint256 transferAmount = 300;

        vm.prank(alice);
        autoToken.transferFrom(bob, alice, transferAmount);

        assertEq(autoToken.balanceOf(alice), transferAmount);
        assertEq(autoToken.balanceOf(bob), 1000 - transferAmount);
    }

    function testInitialSupplyMintedToDeployer() public view {
        uint256 totalSupply = autoToken.totalSupply();
        assertEq(autoToken.balanceOf(address(this)), totalSupply);
    }

    function testTotalSupplyIsCorrect() public view {
        assertEq(autoToken.totalSupply(), autoToken.balanceOf(address(this)));
    }

    function testTransferWorks() public {
        autoToken.transfer(bob, 100 ether); // fund Bob

        vm.prank(bob);
        autoToken.transfer(alice, 50 ether);

        assertEq(autoToken.balanceOf(alice), 50 ether);
        assertEq(autoToken.balanceOf(bob), 50 ether);
    }

    function testApproveSetsAllowance() public {
        uint256 allowanceAmount = 500;

        vm.prank(bob);
        autoToken.approve(alice, allowanceAmount);

        assertEq(autoToken.allowance(bob, alice), allowanceAmount);
    }

    function testTransferFromReducesAllowance() public {
        uint256 allowanceAmount = 500;
        uint256 transferAmount = 200;

        // Arrange
        autoToken.transfer(bob, 1000);

        vm.prank(bob);
        autoToken.approve(alice, allowanceAmount);

        // Act
        vm.prank(alice);
        autoToken.transferFrom(bob, alice, transferAmount);

        // Assert
        assertEq(autoToken.allowance(bob, alice), allowanceAmount - transferAmount);
    }

    function testTransferFromFailsIfAllowanceTooLow() public {
        vm.prank(bob);
        autoToken.approve(alice, 100);

        vm.prank(alice);
        vm.expectRevert();
        autoToken.transferFrom(bob, alice, 200);
    }

    function testApproveOverwritesAllowance() public {
        vm.prank(bob);
        autoToken.approve(alice, 500);

        vm.prank(bob);
        autoToken.approve(alice, 300);

        assertEq(autoToken.allowance(bob, alice), 300);
    }

    function testTransferToZeroAddressReverts() public {
        vm.prank(bob);
        vm.expectRevert();
        autoToken.transfer(address(0), 10);
    }

    function testApproveZeroAddressReverts() public {
        vm.prank(bob);
        vm.expectRevert();
        autoToken.approve(address(0), 100);
    }
}
