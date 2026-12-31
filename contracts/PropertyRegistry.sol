
// SPDX-License-Identifier: MIT

pragma solidity ^0.8.26;

contract PropertyRegistry {

    address public ownershipTransfer;
    // =====================================
    // 1. State Variables
    // =====================================
    address public owner;
    uint public propertyID;
    uint public brokerPropertyID;
    uint public brokerCount;
    // =====================================
    // 2. Errors
    // =====================================
    error Authority(address _address);
    // =====================================
    // 3. Enums
    // =====================================
    enum PropertyStatus { Pending,Approved,Rejected}
    // =====================================
    // 4. Structs
    // =====================================
    struct User {
        string name;
        bool isRegistar;
    }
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

    struct Broker {
        string name;
        uint limit;
        bool isBroker;
        address brokerAddress;
    }

    struct PropertyRegistaThroughtheBroker{
        address propertyOwner;
        string property_Name;
        string property_Location;
        string propertyDetails;
        uint highestPrice;
        uint lowestprice;
        PropertyStatus status;
        bool isListed;
        address brokerAddress_1;
        address brokerAddress_2;
    }
    
    // =====================================
    // 5. Mappings
    // =====================================

    mapping(address => User) public user;

    mapping(uint => PropertyRegistar) public propertyRegistar;

    mapping(address => bool) public isRegisteredBroker;

    mapping(uint => Broker) public broker;

    mapping(uint => PropertyRegistaThroughtheBroker) public propertyRegistaThroughtheBroker;
    
    // =====================================
    // 6. Arrays
    // =====================================

    uint[] public properties;

    uint[] public brokersProperties;
    // =====================================
    // 7. Modifiers
    // =====================================

    modifier onlyOwner() {
        if (msg.sender != owner) {
            revert Authority(msg.sender);
        }
        _;
    }

    // =====================================
    // 8. Constructor
    // =====================================

    constructor() {
        owner = msg.sender;
    }
    // =====================================
    // 9. User Registration
    // =====================================

    function registarUser(string memory _name) external {
        if (user[msg.sender].isRegistar == true) {
            revert("You already have Registar");
        }

        user[msg.sender] = User(_name, true);
    }
    // =====================================
    // 10. Property Registration
    // =====================================

    function requestPropertyRegistration(
        string memory _property_Name,
        string memory _property_Location,
        string memory _propertyDetails,
        uint _highestPrice,
        uint _lowestprice
    ) external {
        require(_lowestprice > 0, "Invalid lowest price");
        require(
            user[msg.sender].isRegistar,
            "First you need to Registar"
        );
        require(
            _highestPrice >= _lowestprice,
            "Invalid price range"
        );
        propertyRegistar[propertyID].registar_address = msg.sender;
        propertyRegistar[propertyID].property_Name = _property_Name;
        propertyRegistar[propertyID].property_Location = _property_Location;
        propertyRegistar[propertyID].propertyDetails = _propertyDetails;
        propertyRegistar[propertyID].highestPrice = _highestPrice;
        propertyRegistar[propertyID].lowestprice = _lowestprice;

        propertyRegistar[propertyID].status = PropertyStatus.Pending;
        propertyRegistar[propertyID].isListed = false;

        properties.push(propertyID);

        propertyID++;
    }


    // =====================================
    // 11. Property Approval
    // =====================================

    function approveProperty(uint property_id) external onlyOwner {

        require(propertyID > property_id,   "This id Does not Exist");
        if (
            propertyRegistar[property_id].status == PropertyStatus.Pending
        ) {
            propertyRegistar[property_id].status = PropertyStatus.Approved;
            propertyRegistar[property_id].isListed = true;
        }
    }

    // =====================================
    // 12. Property Rejection
    // =====================================

    function rejectProperty(uint property_id) external onlyOwner {

        require( propertyID > property_id, "This id does not Exist");
        if (
            propertyRegistar[property_id].status == PropertyStatus.Pending
        ) {
            propertyRegistar[property_id].status = PropertyStatus.Rejected;
        }
    }
    // =====================================
    // 13. Deactivate Listing
    // =====================================

    function deactivateListing(uint property_id) external {

        require(propertyID > property_id,"This id does not Exist");

        require(propertyRegistar[property_id].registar_address == msg.sender,"Not the registrar");
        require(propertyRegistar[property_id].status == PropertyStatus.Approved, "Property is not approved");

        propertyRegistar[property_id].isListed = false;
    }
    // =====================================
    // 14. Property Getters
    // =====================================

    function getProperty(uint property_id) external view returns (PropertyRegistar memory) {
        return propertyRegistar[property_id];
    }
    function getAllProperties() external view returns (uint[] memory) {
        return properties;
    }
    // =====================================
    // 15. Broker Registration
    // =====================================
    function brokerRegistration(string memory _name,uint _limit,address _brokerAddress) external onlyOwner {
        require(brokerCount < 2, "Only two brokers allowed");
        require(_brokerAddress != address(0), "Invalid broker address");
        require(!isRegisteredBroker[_brokerAddress],"Broker already registered");
        require(!broker[brokerCount].isBroker, "Already have account");
        broker[brokerCount] = Broker({
            name: _name,
            limit: _limit,
            isBroker: true,
            brokerAddress: _brokerAddress
        });

        isRegisteredBroker[_brokerAddress] = true;
        brokerCount++;
    }
    // =====================================
    // 15. Property Registration
    // =====================================
    function requestPropertyThroughBroker(

        string memory _property_Name,
        string memory _property_Location,
        string memory _propertyDetails,
        uint _highestPrice,
        uint _lowestprice) external {
            require(_lowestprice > 0, "Invalid lowest price");
            require(_highestPrice >= _lowestprice, "Invalid price range");
            require(brokerCount == 2, "Two brokers must be registered");
            require(user[msg.sender].isRegistar, "First you need to Register");
            propertyRegistaThroughtheBroker[brokerPropertyID].propertyOwner = msg.sender;
            propertyRegistaThroughtheBroker[brokerPropertyID].property_Name = _property_Name;
            propertyRegistaThroughtheBroker[brokerPropertyID].property_Location = _property_Location;
            propertyRegistaThroughtheBroker[brokerPropertyID].propertyDetails = _propertyDetails;
            propertyRegistaThroughtheBroker[brokerPropertyID].highestPrice = _highestPrice;
            propertyRegistaThroughtheBroker[brokerPropertyID].lowestprice = _lowestprice;

            propertyRegistaThroughtheBroker[brokerPropertyID].status = PropertyStatus.Pending;

            propertyRegistaThroughtheBroker[brokerPropertyID].isListed = false;

            if(_lowestprice > 100 ether) {
                propertyRegistaThroughtheBroker[brokerPropertyID].brokerAddress_2 = broker[1].brokerAddress;
            }else if(_lowestprice <= 100 ether && _highestPrice > 100 ether){
                propertyRegistaThroughtheBroker[brokerPropertyID].brokerAddress_1 = broker[0].brokerAddress;
                propertyRegistaThroughtheBroker[brokerPropertyID].brokerAddress_2 = broker[1].brokerAddress;
            }else {
                propertyRegistaThroughtheBroker[brokerPropertyID].brokerAddress_1 = broker[0].brokerAddress;

            }

            brokersProperties.push(brokerPropertyID);
        //
            brokerPropertyID++;

    }

    // approveBrokerProperty()
    function approveBrokerProperty(uint property_id) external  onlyOwner{
        require(brokerPropertyID > property_id, "This id does not exist");
        if (
            propertyRegistaThroughtheBroker[property_id].status == PropertyStatus.Pending
        ) {
            propertyRegistaThroughtheBroker[property_id].status = PropertyStatus.Approved;
            propertyRegistaThroughtheBroker[property_id].isListed = true;
        }
    }
    // rejectBrokerProperty()
    function rejectBrokerProperty(uint property_id) external onlyOwner{
        require(brokerPropertyID > property_id, "This id does not exist");

         if (
            propertyRegistaThroughtheBroker[property_id].status == PropertyStatus.Pending
        ) {
            propertyRegistaThroughtheBroker[property_id].status = PropertyStatus.Rejected;
            propertyRegistaThroughtheBroker[property_id].isListed = false;
        }
    }


    // =====================================
    // 14.Broker Property Getters
    // =====================================

    function getBrokerProperty(uint property_id) external view returns 
    (PropertyRegistaThroughtheBroker memory) {
        return propertyRegistaThroughtheBroker[property_id];
    }
    function getAllBrokerProperties() external view returns (uint[] memory) {
        return brokersProperties;
    }

    // ================================== = = =
    // 13.Broker Deactivate Listing
    // =================================== = =
    function deactivateBrokerListing(uint property_id ) external {
        require(brokerPropertyID > property_id, "This id does not exist");
        require(propertyRegistaThroughtheBroker[property_id].propertyOwner == msg.sender,"Not the registrar");
        require(propertyRegistaThroughtheBroker[property_id].status == PropertyStatus.Approved, "Property is not approved");
        propertyRegistaThroughtheBroker[property_id].isListed = false;

    }

}
