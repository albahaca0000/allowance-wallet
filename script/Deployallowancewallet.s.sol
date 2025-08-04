// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Script, console} from "forge-std/Script.sol";
import {allowancewallet} from "../src/AllowanceWallet.sol";

contract DeployAllowanceWallet is Script {
    function run() public {
        vm.startBroadcast();

        new allowancewallet();

        vm.stopBroadcast();
    }
}
