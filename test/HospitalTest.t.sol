// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import "forge-std/Test.sol";
import "../src/HospitalSystem.sol";

contract HospitalTest is Test {
    HospitalSystem hospital;
    address patient = address(0x1);
    address doctor = address(0x2);
    
    function setUp() public {
        hospital = new HospitalSystem();
        hospital.registerDoctor(doctor, "Dr. Smith", "Cardiology");
        
        vm.prank(patient);
        hospital.registerPatient("John Doe", 30);
    }
    
    function testRegisterPatient() public {
        (string memory name, uint256 age,) = hospital.getPatient(patient);
        assertEq(name, "John Doe");
        assertEq(age, 30);
    }
    
    function testScheduleAppointment() public {
        uint256 futureTime = block.timestamp + 1 days;
        
        vm.prank(patient);
        hospital.scheduleAppointment(doctor, futureTime, "Checkup");
        
        (address p, address d, uint256 timestamp, string memory notes, bool completed) = hospital.appointments(0);
        assertEq(p, patient);
        assertEq(d, doctor);
        assertEq(timestamp, futureTime);
        assertEq(notes, "Checkup");
        assertFalse(completed);
    }
    
    function testCompleteAppointment() public {
        uint256 futureTime = block.timestamp + 1 days;
        
        vm.prank(patient);
        hospital.scheduleAppointment(doctor, futureTime, "Checkup");
        
        vm.prank(doctor);
        hospital.completeAppointment(0);
        
        (,,,,bool completed) = hospital.appointments(0);
        assertTrue(completed);
    }
}
