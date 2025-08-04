// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Test, console} from "forge-std/Test.sol";
import {allowancewallet} from "../src/AllowanceWallet.sol";

contract CounterTest is Test {
    allowancewallet public aw;
    RevertingReceiver public ac;
    address user = address(2323);
    address spender = address(2000);
    uint256 wa = 10 ether;

    function setUp() public {
        aw = new allowancewallet();
        ac = new RevertingReceiver();
        vm.deal(user, 1000 ether);
        vm.deal(address(ac), 1000 ether);
    }

    function testDepositSucceeds() public {
        vm.prank(user);
        aw.deposit{value: 20 ether}();

        assertEq(aw.total(), 20 ether);
    }

    function testDepositFailsOnZeroAmount() public {
        vm.prank(user);
        vm.expectRevert();
        aw.deposit{value: 0 ether}();
    }

    function testDepositFailsOnBelowMinimum() public {
        vm.prank(user);
        vm.expectRevert();
        aw.deposit{value: 0.00009 ether}();
    }

    function testWithdrawSucceeds() public {
        vm.startPrank(user);
        uint256 bd = address(user).balance;
        aw.deposit{value: wa}();
        aw.withdraw(wa);
        uint256 afw = address(user).balance;
        vm.stopPrank();
        assertEq(bd, afw);
    }

    function testWithdrawFailsOnZeroAmount() public {
        vm.prank(user);
        aw.deposit{value: wa}();
        vm.expectRevert();
        aw.withdraw(0 ether);
    }

    function testWithdrawFailsOnBelowMinimum() public {
        vm.prank(user);
        aw.deposit{value: wa}();
        vm.expectRevert();
        aw.withdraw(0.00005 ether);
    }

    function testWithdrawFailsOnInsufficientBalance() public {
        vm.prank(user);
        aw.deposit{value: wa}();
        vm.expectRevert();
        aw.withdraw(200 ether);
    }

    function testWithdrawFailsOnTransferFailure() public {
        vm.startPrank(address(ac));
        aw.deposit{value: wa}();
        vm.expectRevert();
        aw.withdraw(wa);
    }

    function testApproveSucceeds() public {
        vm.startPrank(user);
        aw.deposit{value: 100 ether}();
        aw.approve(spender, 50 ether);
        assertEq(aw.balances(user), 100 ether);
        assertEq(aw.allowances(user, spender), 50 ether);
        vm.stopPrank();
    }

    function testApproveFailsOnBelowMinimum() public {
        vm.startPrank(user);
        aw.deposit{value: 100 ether}();
        vm.expectRevert();
        aw.approve(spender, 0.00005 ether);
    }

    function testWithdrawFromSucceeds() public {
        vm.startPrank(user);
        aw.deposit{value: 100 ether}();
        aw.approve(spender,30 ether);
        vm.stopPrank();

        vm.startPrank(spender);
        aw.withdrawFrom(user, 30 ether);
        vm.stopPrank();

        assertEq(address(spender).balance, 30 ether);
    }
    function testWithdrawFromFailsOnOwnerLowBalance() public {
        vm.startPrank(user);
        aw.deposit{value: 100 ether}();
        aw.approve(spender,30 ether);
        vm.stopPrank();

        vm.startPrank(spender);
        vm.expectRevert();
        aw.withdrawFrom(user, 110 ether);
        vm.stopPrank();
    }
    function testWithdrawFromFailsOnLowAllowance() public {
        vm.startPrank(user);
        aw.deposit{value: 100 ether}();
        aw.approve(spender,30 ether);
        vm.stopPrank();

        vm.startPrank(spender);
        vm.expectRevert();
        aw.withdrawFrom(user, 40 ether);
        vm.stopPrank();
    }
    function testWithdrawFromFailsOnTransferFailure() public {
        vm.startPrank(user);
        aw.deposit{value: 100 ether}();
        aw.approve(address(ac),30 ether);
        vm.stopPrank();

        vm.startPrank(address(ac));
        vm.expectRevert();
        aw.withdrawFrom(user, 20 ether);
        vm.stopPrank();
    }
    function testWithdrawFromReducesAllowance() public {
        uint256 beforApprove;
        uint256 afterApprove;
        uint256 afterwithdrawFrom;
        vm.startPrank(user);
        beforApprove = aw.allowances(user,spender);
        console.log(beforApprove);
        aw.deposit{value: 100 ether}();
        aw.approve(spender,30 ether);
        afterApprove = aw.allowances(user,spender);
        console.log(afterApprove);
        vm.stopPrank();
        vm.startPrank(spender);
        aw.withdrawFrom(user, 30 ether);
        afterwithdrawFrom = aw.allowances(user,spender);
        console.log(afterwithdrawFrom);
        vm.stopPrank();
        assertEq(beforApprove, afterwithdrawFrom);
    }

}

contract RevertingReceiver {
    fallback() external payable {
        revert("No ETH accepted");
    }

    receive() external payable {
        revert("No ETH accepted");
    }
}
