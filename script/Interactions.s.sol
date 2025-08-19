// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.18;

import {Script, console} from "forge-std/script.sol";
import {DevOpsTools} from "lib/foundry-devops/src/DevOpsTools.sol";
import {FundMe} from "../src/FundMe.sol";

contract FundFundMe is Script {
    uint256 constant SEND_VALUE = 1e16; //0.01 ether
    address USER = makeAddr("user");

    function fundFundMe(address MostRecentlyDeployed) public {
        vm.deal(USER, 10 ether);
        vm.startBroadcast(USER);
        FundMe(payable(MostRecentlyDeployed)).fund{value: SEND_VALUE}();
        vm.stopBroadcast();

        console.log(
            "Funded FundMe %s with %s",
            MostRecentlyDeployed,
            SEND_VALUE
        );
    }

    function run() external {
        address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment(
            "FundMe",
            block.chainid
        );

        fundFundMe(mostRecentlyDeployed);
    }
}

contract WithdrawFundMe is Script {
    function withdrawFundMe(address mostRecentlyDeployed) public {
        FundMe fundMeContract = FundMe(payable(mostRecentlyDeployed));
        address owner = fundMeContract.getOwner();
        uint256 fundMeBalance = mostRecentlyDeployed.balance;

        vm.startBroadcast(owner);
        fundMeContract.withdraw();
        vm.stopBroadcast();

        console.log("Owner Withdrawn %s", fundMeBalance);
    }

    function run() external {
        address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment(
            "FundMe",
            block.chainid
        );
        withdrawFundMe(mostRecentlyDeployed);
    }
}
