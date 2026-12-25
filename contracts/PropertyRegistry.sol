//SPDX-License-identifier: MIT 

pragma solidity ^0.8.26;

contract PropertyRegistry {

    // State Variable 
    address public owner;
    uint public propertyID;

    // array
    uint [] public properties;
    // enum
    enum PropertyStatus { Pending, Approved,Rejected }
    // modifier 
    // only onwer 
    modifier onlyOwner() {  if(msg.sender != owner){ revert Authority(msg.sender); } _;}
    // struct 
    // user registration
    struct User {
        string name;
        bool isRegistar;
    }
    mapping(address => User) public user;
    // User Property Registration onlyOwner
    struct PropertyRegistar {
        address registar_address;
        string property_Name;
        string property_Location;
        string propertyDetails;
        uint highestPrice;
        uint lowestprice;
        PropertyStatus status;
        bool isListed;
    }

    mapping(uint => PropertyRegistar) public propertyRegistar;
    mapping(address => bool) public isRegisteredBroker;

    // Constructor 
    constructor() {owner = msg.sender;}
    error Authority(address _address);
    // broker map
    uint public brokerCount;
    struct Broker {
        string name;
        uint limit;
        bool isBroker;
        address brokerAddress;
    }
    mapping(uint => Broker) public broker;
    // Function
    function registarUser(string memory _name) external {
        if(user[msg.sender].isRegistar == true) {
            revert("You already have Registar");
        }
        user[msg.sender] = User(_name, true);
    }
    // -- 
    function requestPropertyRegistration(
         string memory _property_Name,
         string memory _property_Location, 
         string memory _propertyDetails, 
         uint _highestPrice,
         uint _lowestprice

    ) external {
        require(user[msg.sender].isRegistar, "First you need to Registar");
        require(_highestPrice >= _lowestprice, "Invalid price range");
        propertyRegistar[propertyID].registar_address = msg.sender;
        propertyRegistar[propertyID].property_Name = _property_Name;
        propertyRegistar[propertyID].property_Location = _property_Location;
        propertyRegistar[propertyID].propertyDetails = _propertyDetails;
        propertyRegistar[propertyID].highestPrice = _highestPrice;
        propertyRegistar[propertyID].lowestprice = _lowestprice;
        propertyRegistar[propertyID].status = PropertyStatus.Pending;
        propertyRegistar[propertyID].isListed = false;

        //
        properties.push(propertyID);
        // 
        propertyID++;
    }

    function approveProperty(uint property_id) external onlyOwner{
        require(propertyID > property_id, "This id Does not Exist");
        if(propertyRegistar[property_id].status == PropertyStatus.Pending) {
            propertyRegistar[property_id].status = PropertyStatus.Approved;
            propertyRegistar[property_id].isListed = true;
        }
    }

    function rejectProperty(uint property_id) external onlyOwner{
          require(propertyID > property_id, "This id does not Exist");
        if(propertyRegistar[property_id].status == PropertyStatus.Pending) {
            propertyRegistar[property_id].status = PropertyStatus.Rejected;
        }
    }

    function deactivateListing(uint property_id) external {
        require(propertyID > property_id, "This id doesn not Exist");
        require(propertyRegistar[property_id].registar_address == msg.sender);
        propertyRegistar[property_id].isListed = false;

    }
    function getProperty(uint property_id) external view returns(PropertyRegistar memory){
        return propertyRegistar[property_id];
    }

    function getAllProperties() external view returns(uint[] memory){
        return properties;
    }
    
    // borker registar 
    function brokerRegistration(string memory _name, uint _limit, address _brokerAddress) external onlyOwner {
        require(!isRegisteredBroker[_brokerAddress], "Broker already registered");
        require(!broker[brokerCount].isBroker , "Already have account");
        require(broker[brokerCount].brokerAddress != _brokerAddress, "same address" );
        require(brokerCount < 2, "Only two brokers allowed");
        require(_brokerAddress != address(0), "Invalid broker address");
            broker[brokerCount] = Broker({name:_name, limit: _limit,
            isBroker: true, brokerAddress: _brokerAddress});
            isRegisteredBroker[_brokerAddress] = true;
            brokerCount++;
            } 

}