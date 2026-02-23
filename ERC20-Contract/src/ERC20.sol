// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/* A simple implentation of ERC20 oken standard
 The contract allows: 
 Creating a token with custom name, symbol and total supply
 Transferring tokens to another address
 Approving other address to spend tokens
 Transferring tokens on behalf of someone else(allowance system)
*/

contract ERC20 {
    string tokenName;
    string tokenSymbol;
    uint256 tokenTotalSupply;
    address owner;

    mapping (address => uint256) balance; // mapping to store balances
    mapping (address => mapping(address => uint256)) tokenAllowance; // Nested mapping to store allowances


    event Transfer (address indexed from, address indexed to, uint256 value); // Transfer event to be emitted everytime tokens move
    event Approval(address indexed owner, address indexed spender, uint256 value); // Approval event to be emitted anytime someone approves another address to spend tokens on their behalf.
    
    // Where we will define the name, symbol, total supply, and owner of the ERC20 token upon deployment. This will be defined in my script. 
    constructor(string memory _name, string memory _symbol, uint256 _tokenTotalSupply) {
        tokenName = _name;
        tokenSymbol = _symbol;
        tokenTotalSupply = _tokenTotalSupply;
        owner = msg.sender; // The address deploying the contract becomes the owner

        balance[msg.sender] = _tokenTotalSupply; // The owner will have the entire token supply upon deployment
        emit Transfer(address(0), msg.sender, _tokenTotalSupply); // Emitting the transfer event here because the owner is receiving the entire token supply
    }

    // Returns the token name
    function name() public view returns (string memory) {
        return tokenName;  
    }

    // Returns the token symbol
    function symbol() public view returns (string memory) {
        return tokenSymbol;
    }

    // Returns the decimals of the token according to Ether's decimal system
    function decimals() public pure returns (uint8) {
        return 18;
    }

    // Returns the total token supply
    function totalSupply() public view returns (uint256) {
        return tokenTotalSupply;
    }

    // Returns the balance of the owner of the contract
    function balanceOf(address _owner) public view returns (uint256) {
        return balance[_owner];     
    }
    
    // Transfers tokens from address calling the function(sender) to another address 
    function transfer(address _to, uint256 _value) public returns (bool) {

        // Checks the sender has enough balance to transfer the stated value
        require (balance [msg.sender] >= _value, "Insufficient Funds");

        // Checks the value is not zero
        require(_value > 0, "can't send zero value");

        // Checks the address recieving the tokens is not address zero
        require (_to != address(0), "Address zero detected");

        // Updates the balance of the sender and reciever
        balance[msg.sender] = balance[msg.sender] - _value;
        balance[_to] = balance[_to] + _value;

        // Emit transfer event (from, to, value)
        emit Transfer(msg.sender, _to, _value);

        return true;
    }

    // transferFrom allows a spender to transfer token from one address to another, only if it has been approved
    function transferFrom(address _from, address _to, uint256 _value) public returns (bool) {

        // Checks balance to ensure the spender has enough funds
        require(balance [_from] >= _value, "Insufficient Funds");

        // Checks the value is not zero
        require(_value > 0, "Can't send zero value");

        // Checks the spender has been approved the funds
        require(_value <= tokenAllowance[_from][msg.sender], "Funds not approved");

        // Checks the spender and reciever is not address zero
        require(_from != address(0) && _to != address(0), "Address zero dectected");

        // Reduce the allowance
        tokenAllowance[_from][msg.sender] =  tokenAllowance[_from][msg.sender] - _value;

        // // Updates the balance of the spender and reciever
        balance[_from] = balance[_from] - _value;
        balance[_to] = balance[_to] + _value;

        // Emit transfer event (from, to, value)
        emit Transfer(_from, _to, _value);

        return true;
    }

    // Approves the spender to spend tokens on behalf of the owner
    function approve(address _spender, uint256 _value) public returns(bool) {

        // Prevents approving zero address
        require(_spender != address(0), "Address zero detected");

        // Resets the allowance to 0 before recieving a new approved allowance
        require(_value == 0 || tokenAllowance[msg.sender][_spender] == 0, "tokenAllowance must reset to 0 first");

        // Set the approved allownce
        tokenAllowance[msg.sender][_spender] = tokenAllowance[msg.sender][_spender] + _value;

        // Emits an Approval event(owner, spender, value)
        emit Approval(msg.sender, _spender, _value);

        return true;
    }

    // Returns how much the spendr is allowed to spend
    function allowance(address _owner, address _spender) public view returns (uint256) {
        return tokenAllowance[_owner][_spender];
    }
}