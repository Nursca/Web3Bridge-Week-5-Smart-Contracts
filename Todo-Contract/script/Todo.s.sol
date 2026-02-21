// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Script} from "forge-std/Script.sol";
import {Todo} from "../src/Todo.sol";

contract TodoScript is Script {
    Todo public counter;

    function setUp() public {}

    function run() public {
        vm.startBroadcast();

        counter = new Todo();

        vm.stopBroadcast();
    }
}
