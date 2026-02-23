// SPDX-License-Identifier: MIT
pragma solidity ^0.8.3;

interface IREC20 {
    function transfer(address _to, uint256 _value) external returns (bool success);
    function balanceOf(address _onwer) external view returns (uint256);
    function transferFrom(address _from, address _to, uint256 _value) external returns (bool success);
    
}
/* School Management Contract
This Contract:
- Registers students (with tokens)
- Registerss staff (only owner)
- Pay staff salaries (with tokens)
- Suspends/Unsuspends staff
 */

contract NexusSchools {
    IREC20 public paymentToken; // ERC20 token used for school payments

    address owner; // Owner of the contract(school administrator)

    mapping (uint256 => uint256) public studentLevel; // Mapping of student level => school fee
    mapping (address => bool) public hasRegistered; // Mapping to track whether an address has already registered as a student. 

    uint256 private constant SALARY = 10000e18; // Fixed salary paid to staff

    // Where the studentlevel fees will be defined and store ERC20 token address and sets owner
    constructor(address _tokenAddress) {
        studentLevel[100] = 1000e18;
        studentLevel[200] = 2000e18;
        studentLevel[300] = 3000e18;
        studentLevel[400] = 4000e18;

        paymentToken = IREC20(_tokenAddress);

        owner = msg.sender;
    }

    // Struct to store student details
    struct Student {
        string name;
        uint256 id;
        uint256 level;
        address studentAddress;
        bool hasPaid; // indicates if fee has been paid
        uint256 paidAt; // Timestamp of payment
    }

    // Struct to store staff details 
    struct Staff {
        string name;
        uint256 id;
        address staffAddress;
        bool suspended; // indicates if staff is suspended
    }

    // Arrays storing all registered students and staffs
    Student[] public students;
    Staff[] public staffs;
    
    // Counters to generate unique IDs
    uint256 studentId;
    uint256 staffId;

    // Modifier to restrict access to owner only and contiune the rest of the code after running the modifier
    modifier onlyOwner() {
        _onlyOwner();
        _;
    }

    function _onlyOwner() internal view {
        require(msg.sender == owner, "Not Owner");
    }

    // Adds a new staff member. Only owner can call this. 
    function addStaff(string memory _name, address _staffAddress) external onlyOwner {
        require(_staffAddress != address(0), "Address zero detected");

        // Prevents duplicate staff registration
        for (uint256 i = 0; i < staffs.length; i++) {
            require(staffs[i].staffAddress != _staffAddress, "Staff already registered");
        }
        staffId = staffId + 1; // Generate new ID
        Staff memory newStaff = Staff({id: staffId, name: _name, staffAddress: _staffAddress, suspended: false}); // Create new staff struct in memory
        staffs.push(newStaff); // stores in array
        
    }

    // Registers a new students 
    function addStudent(string memory _name, uint256 _level) external {
        require(!hasRegistered[msg.sender], "Already registered");

        // Generate student ID
        studentId = studentId + 1;
        // Only allowed levels
        require(_level == 100 || _level == 200 || _level == 300 || _level == 400, "Student level must be 100, 200, 300, or 400");

        // Get required fee for student to registered level 
        uint256 fee = studentLevel[_level];
        require(fee > 0, "Incorect fee amount");

        // Student must approve this contract before registration
        // transferFrom allows this contract to withdraw the required fee from the student's wallet
        // The fee is the moved to the Nexus Schools contract balance
        bool success = paymentToken.transferFrom(msg.sender, address(this), fee);
        require (success, "Fee payment failed");

        hasRegistered[msg.sender] = true;

        //Creates student's record and pushes to the students array
        Student memory newStudent = Student({id: studentId, name: _name, level: _level, studentAddress: msg.sender, hasPaid: true, paidAt: block.timestamp});
        students.push(newStudent);
    }

    // Removes student by ID, only Owner can call this function 
    function removeStudent(uint256 _id) external onlyOwner {
        for (uint256 i = 0; i < students.length; i++) {
            if (students[i].id == _id) {
                address studentAddr = students[i].studentAddress;
                students[i] = students[students.length - 1];
                students.pop();
                hasRegistered[studentAddr] = false;
                return;
            }
        }
        revert("Student not found");
    }

    // Suspends staff, also prevents salary payment
    function suspendStaff(uint256 _id) external onlyOwner {
        for (uint256 i = 0; i < staffs.length; i++) {
            if (staffs[i].id == _id) {
                staffs[i].suspended = true;
                return;
            }
        }
        revert("Staff not found");
    }

    function unsuspendStaff(uint256 _id) external onlyOwner {
        for (uint256 i = 0; i < staffs.length; i++) {
            if (staffs[i].id == _id) {
                staffs[i].suspended = false;
                return;
            }
        }
        revert("Staff not found");
    }

    // Pay salary to staff, the staff must exist, must not be suspended 
    // and the contract must have enough token balance
    function payStaff(uint256 _id) external onlyOwner {
        address staffstaffAddress;
        for (uint256 i = 0; i < staffs.length; i++) {
            if (staffs[i].id == _id) {
                require(!staffs[i].suspended, "Staff is suspended");
                require(staffs[i].staffAddress != address(0), "Invalid Staff");
                staffstaffAddress = staffs[i].staffAddress;
            }
        }
        require(paymentToken.balanceOf(address(this)) >= SALARY,"Insufficient Funds");

        bool success = paymentToken.transfer(staffstaffAddress, SALARY);
        require(success, "Transfer failed");
    }

    // To get staff's details by Id
    function getStaff(uint256 _id) external view returns (Staff memory) {
        for (uint256 i = 0; i <  staffs.length; i++) {
            if (staffs[i].id == _id) {
                return staffs[i];
            }
        }
        revert("Staff not found");
    }

    // To get a student's details by Id
    function getStudent(uint256 _id) external view returns (Student memory) {
        for (uint256 i = 0; i < students.length; i++) {
            if (students[i].id == _id) {
                return students[i];
            }
        }
        revert("Student not found");
    }

    // To get all staffs
    function getAllStaff() external view returns (Staff[] memory) {
        return staffs;
    }

    // To get all students 
    function getAllStudent() external view returns (Student[] memory) {
        return students;        
    }
    
}