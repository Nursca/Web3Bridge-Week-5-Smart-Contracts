// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Script} from "forge-std/Script.sol";
import {SaveAssets} from "../src/SaveAssets.sol";

contract SaveAssetsScript is Script {
    SaveAssets public counter;

    function setUp() public {}

    function run() public {
        vm.startBroadcast();

        counter = new SaveAssets(0xCf1aC3da9BF424D160A43180089173AdC5092a8d);

        vm.stopBroadcast();
    }
}
