// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

contract HospitalSystem {
    struct Patient {
        string name;
        uint256 age;
        string medicalHistory;
        bool exists;
    }
    
    struct Doctor {
        string name;
        string specialization;
        bool isActive;
        bool exists;
    }
    
    struct Appointment {
        address patient;
        address doctor;
        uint256 timestamp;
        string notes;
        bool completed;
    }
    
    mapping(address => Patient) public patients;
    mapping(address => Doctor) public doctors;
    mapping(uint256 => Appointment) public appointments;
    
    uint256 public appointmentCount;
    address public admin;
    
    event PatientRegistered(address indexed patient, string name);
    event DoctorRegistered(address indexed doctor, string name);
    event AppointmentScheduled(uint256 indexed appointmentId, address patient, address doctor);
    event AppointmentCompleted(uint256 indexed appointmentId);
    
    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin");
        _;
    }
    
    modifier onlyDoctor() {
        require(doctors[msg.sender].exists && doctors[msg.sender].isActive, "Only active doctor");
        _;
    }
    
    modifier onlyPatient() {
        require(patients[msg.sender].exists, "Only registered patient");
        _;
    }
    
    constructor() {
        admin = msg.sender;
    }
    
    function registerPatient(string memory _name, uint256 _age) external {
        patients[msg.sender] = Patient(_name, _age, "", true);
        emit PatientRegistered(msg.sender, _name);
    }
    
    function registerDoctor(address _doctor, string memory _name, string memory _specialization) external onlyAdmin {
        doctors[_doctor] = Doctor(_name, _specialization, true, true);
        emit DoctorRegistered(_doctor, _name);
    }
    
    function scheduleAppointment(address _doctor, uint256 _timestamp, string memory _notes) external onlyPatient {
        require(doctors[_doctor].exists && doctors[_doctor].isActive, "Invalid doctor");
        require(_timestamp > block.timestamp, "Invalid timestamp");
        
        appointments[appointmentCount] = Appointment(msg.sender, _doctor, _timestamp, _notes, false);
        emit AppointmentScheduled(appointmentCount, msg.sender, _doctor);
        appointmentCount++;
    }
    
    function completeAppointment(uint256 _appointmentId) external onlyDoctor {
        require(appointments[_appointmentId].doctor == msg.sender, "Not your appointment");
        require(!appointments[_appointmentId].completed, "Already completed");
        
        appointments[_appointmentId].completed = true;
        emit AppointmentCompleted(_appointmentId);
    }
    
    function updateMedicalHistory(address _patient, string memory _history) external onlyDoctor {
        require(patients[_patient].exists, "Patient not found");
        patients[_patient].medicalHistory = _history;
    }
    
    function getPatient(address _patient) external view returns (string memory, uint256, string memory) {
        require(patients[_patient].exists, "Patient not found");
        Patient memory p = patients[_patient];
        return (p.name, p.age, p.medicalHistory);
    }
}
