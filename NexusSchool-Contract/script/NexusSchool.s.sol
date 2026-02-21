// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Script} from "forge-std/Script.sol";
import {NexusSchools} from "../src/NexusSchool.sol";

contract NexusSchoolScript is Script {
    NexusSchools public counter;

    function setUp() public {}

    function run() public {
        vm.startBroadcast();

        counter = new NexusSchools(0xCf1aC3da9BF424D160A43180089173AdC5092a8d);

        vm.stopBroadcast();
    }
}
