// SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";

contract FundMeTest is Test {
    // Before running a test, foundry will run this first
    FundMe fundMe;

    uint256 USER_STARTING_BALANCE = 10e18;
    uint256 FUND_AMOUNT = 1e17;

    address USER = makeAddr("user");

    function setUp() external {
        DeployFundMe deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run();
        vm.deal(USER, USER_STARTING_BALANCE); // giving user the starting balance
    }

    function testMinimumDollarIsFive() public view {
        assertEq(fundMe.getMinimumUsd(), 5e18);
    }

    function testOwnerIsMsgSender() public view {
        assertEq(fundMe.getOwner(), msg.sender);
    }

    function testPriceFeedVersionIsAccurate() public view {
        assertEq(fundMe.getVersion(), 4);
    }

    function testShouldRevertIfNotEnoughETHSent() public {
        vm.expectRevert();
        fundMe.fund();
    }

    function testFundUpdatesFundedDataStructure() public {
        vm.prank(USER);
        fundMe.fund{value: FUND_AMOUNT}();

        uint256 amountFunded = fundMe.getAddressToAmountFunded(USER);
        assertEq(amountFunded, FUND_AMOUNT);
    }

    function testAddsFunderToArrayOfFunders() public {
        vm.prank(USER);
        fundMe.fund{value: FUND_AMOUNT}();

        assertEq(fundMe.getFunder(0), USER);
    }

    modifier funded() {
        vm.prank(USER);
        fundMe.fund{value: FUND_AMOUNT}();
        _;
    }

    function testOnlyOwnerCanWithdraw() public funded {
        vm.expectRevert();
        vm.prank(USER);
        fundMe.withdraw();
    }

    function testWithDrawWithASingleFunder() public funded {
        // Arrange
        address owner = fundMe.getOwner();
        uint256 OWNER_BALANCE_BEFORE_WITHDRAW = address(owner).balance;
        uint256 FUNDME_CONTRACT_BALANCE = address(fundMe).balance;

        // Act
        vm.prank(msg.sender);
        fundMe.withdraw();

        uint256 OWNER_BALANCE_AFTER_WITHDRAW = address(owner).balance;
        // Assert
        assertEq(
            OWNER_BALANCE_AFTER_WITHDRAW,
            OWNER_BALANCE_BEFORE_WITHDRAW + FUNDME_CONTRACT_BALANCE
        );
    }

    function testWithCheaperDrawWithASingleFunder() public funded {
        // Arrange
        address owner = fundMe.getOwner();
        uint256 OWNER_BALANCE_BEFORE_WITHDRAW = address(owner).balance;
        uint256 FUNDME_CONTRACT_BALANCE = address(fundMe).balance;

        // Act
        vm.prank(msg.sender);
        fundMe.cheaperWithdraw();

        uint256 OWNER_BALANCE_AFTER_WITHDRAW = address(owner).balance;
        // Assert
        assertEq(
            OWNER_BALANCE_AFTER_WITHDRAW,
            OWNER_BALANCE_BEFORE_WITHDRAW + FUNDME_CONTRACT_BALANCE
        );
    }

    function testWithDrawWithASingleFunderAlsoGas() public funded {
        uint256 FUNDME_CONTRACT_BALANCE = address(fundMe).balance;
        uint256 OWNER_BALANCE_BEFORE_WITHDRAW = address(msg.sender).balance;

        vm.txGasPrice(1);
        vm.prank(msg.sender);
        uint256 gasStart = gasleft();
        fundMe.withdraw();
        uint256 gasUsed = gasStart - gasleft();

        uint256 OWNER_BALANCE_AFTER_WITHDRAW = address(msg.sender).balance;

        // Calculate expected balance after accounting for gas costs
        uint256 gasCost = gasUsed * tx.gasprice;
        console.log("gasCost", gasCost);
        assertEq(
            OWNER_BALANCE_AFTER_WITHDRAW,
            (OWNER_BALANCE_BEFORE_WITHDRAW + FUNDME_CONTRACT_BALANCE)
        );
    }

    function testCheaperWithDrawWithMultipleFunders() public funded {
        for (uint160 funderIndex = 1; funderIndex < 11; funderIndex++) {
            hoax(address(funderIndex), USER_STARTING_BALANCE);
            fundMe.fund{value: FUND_AMOUNT}();
        }

        address owner = fundMe.getOwner();
        uint256 OWNER_BALANCE_BEFORE_WITHDRAW = address(owner).balance;
        uint256 FUNDME_CONTRACT_BALANCE = address(fundMe).balance;

        uint256 gasStart = gasleft();

        vm.prank(msg.sender);
        fundMe.cheaperWithdraw();

        uint256 gasUsed = gasStart - gasleft();
        uint256 gasCost = gasUsed * tx.gasprice;

        uint256 OWNER_BALANCE_AFTER_WITHDRAW = address(owner).balance;
        // Assert
        assertEq(address(fundMe).balance, 0);
        assertEq(
            OWNER_BALANCE_AFTER_WITHDRAW,
            OWNER_BALANCE_BEFORE_WITHDRAW + FUNDME_CONTRACT_BALANCE - gasCost
        );
    }

    function testWithDrawWithMultipleFunders() public funded {
        for (uint160 funderIndex = 1; funderIndex < 11; funderIndex++) {
            hoax(address(funderIndex), USER_STARTING_BALANCE);
            fundMe.fund{value: FUND_AMOUNT}();
        }

        address owner = fundMe.getOwner();
        uint256 OWNER_BALANCE_BEFORE_WITHDRAW = address(owner).balance;
        uint256 FUNDME_CONTRACT_BALANCE = address(fundMe).balance;

        uint256 gasStart = gasleft();

        vm.prank(msg.sender);
        fundMe.withdraw();

        uint256 gasUsed = gasStart - gasleft();
        uint256 gasCost = gasUsed * tx.gasprice;

        uint256 OWNER_BALANCE_AFTER_WITHDRAW = address(owner).balance;
        // Assert
        assertEq(address(fundMe).balance, 0);
        assertEq(
            OWNER_BALANCE_AFTER_WITHDRAW,
            OWNER_BALANCE_BEFORE_WITHDRAW + FUNDME_CONTRACT_BALANCE - gasCost
        );
    }
}
