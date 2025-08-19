// SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";
import {FundFundMe, WithdrawFundMe} from "../../script/Interactions.s.sol";

contract InteractionsTest is Test {
    FundMe fundMe;
    FundFundMe fundFundMe;
    WithdrawFundMe withdrawFundMe;

    uint256 USER_STARTING_BALANCE = 10e18;
    uint256 FUND_AMOUNT = 1e17;

    address USER = makeAddr("user");

    function setUp() external {
        DeployFundMe deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run();
        vm.deal(USER, USER_STARTING_BALANCE); // giving user the starting balance

        fundFundMe = new FundFundMe();
        withdrawFundMe = new WithdrawFundMe();
    }

    function testUserCanFundInteractions() public {
        fundFundMe.fundFundMe(address(fundMe));

        assertGt(address(fundMe).balance, 0);
    }

    function testUserCanWithdrawInteractions() public {
        fundFundMe.fundFundMe(address(fundMe));

        withdrawFundMe.withdrawFundMe(address(fundMe));

        assertEq(address(fundMe).balance, 0);
    }
}
