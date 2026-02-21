// SPDX-License-Identifier: MIT
pragma solidity ^0.8.3;

interface IREC20 {
    function transfer(address _to, uint256 _value) external returns (bool success);
    function balanceOf(address _onwer) external view returns (uint256);
    function transferFrom(address _from, address _to, uint256 _value) external returns (bool success);
    
}

contract NexusSchools {
    IREC20 public paymentToken;

    address owner;

    mapping (uint256 => uint256) public studentLevel;
    mapping (address => bool) public hasRegistered;

    uint256 private constant SALARY = 10000e18;

    constructor(address _tokenAddress) {
        studentLevel[100] = 1000e18;
        studentLevel[200] = 2000e18;
        studentLevel[300] = 3000e18;
        studentLevel[400] = 4000e18;

        paymentToken = IREC20(_tokenAddress);

        owner = msg.sender;
    }

    struct Student {
        string name;
        uint256 id;
        uint256 level;
        address studentAddress;
        bool hasPaid;
        uint256 paidAt;
    }
    struct Staff {
        string name;
        uint256 id;
        address staffAddress;
        bool suspended;
    }

    Student[] public students;
    Staff[] public staffs;
    
    uint256 studentId;
    uint256 staffId;

    modifier onlyOwner() {
        _onlyOwner();
        _;
    }

    function _onlyOwner() internal view {
        require(msg.sender == owner, "Not Owner");
    }


    function addStaff(string memory _name, address _staffAddress) external onlyOwner {
        require(_staffAddress != address(0), "Address zero detected");
        for (uint256 i = 0; i < staffs.length; i++) {
            require(staffs[i].staffAddress != _staffAddress, "Staff already registered");
        }
        staffId = staffId + 1;
        Staff memory newStaff = Staff({id: staffId, name: _name, staffAddress: _staffAddress, suspended: false});
        staffs.push(newStaff); 
        
    }

    function addStudent(string memory _name, uint256 _level) external {
        require(!hasRegistered[msg.sender], "Already registered");

        studentId = studentId + 1;
        require(_level == 100 || _level == 200 || _level == 300 || _level == 400, "Student level must be 100, 200, 300, or 400");

        uint256 fee = studentLevel[_level];
        require(fee > 0, "Incorect fee amount");

        bool success = paymentToken.transferFrom(msg.sender, address(this), fee);
        require (success, "Fee payment failed");

        hasRegistered[msg.sender] = true;
        Student memory newStudent = Student({id: studentId, name: _name, level: _level, studentAddress: msg.sender, hasPaid: true, paidAt: block.timestamp});
        students.push(newStudent);
    }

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

    function getAllStaff() external view returns(Staff[] memory) {
        return staffs;
        
    }

    function getStudent(uint256 _id) external view returns (Student memory) {
        for (uint256 i = 0; i < students.length; i++) {
            if (students[i].id == _id) {
                return students[i];
            }
        }
        revert("Student not found");
    }

    function getAllStudent() external view returns (Student[] memory) {
        return students;        
    }

}