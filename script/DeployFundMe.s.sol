// SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

import {Script, console} from "forge-std/Script.sol";
import {FundMe} from "../src/FundMe.sol";
import {HelperConfig} from "../script/HelperConfig.s.sol";

contract DeployFundMe is Script {
    FundMe fundMe;

    function run() external returns (FundMe) {
        // vm.startBroadcast will use (msg.sender) to deploy this contract
        HelperConfig helperConfig = new HelperConfig();
        address ethUsdpriceFeedAddress = helperConfig.activeNetworkConfig();
        vm.startBroadcast();
        fundMe = new FundMe(ethUsdpriceFeedAddress);
        vm.stopBroadcast();

        return fundMe;
    }
}
