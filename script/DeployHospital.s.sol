// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import "forge-std/Script.sol";
import "../src/HospitalSystem.sol";

contract DeployHospital is Script {
    function run() external {
        vm.startBroadcast();
        
        HospitalSystem hospital = new HospitalSystem();
        
        vm.stopBroadcast();
        
        console.log("HospitalSystem deployed at:", address(hospital));
    }
}
