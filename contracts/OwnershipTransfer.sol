
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;


import "./interfaces/IPropertyRegistry.sol";


contract OwnershipTransfer {

    IPropertyRegistry public registry;

    // -- State Varibale ---
    address public propertyRegistry;
    uint public purchaseID;

    // Enum ---- 
    enum RegistrationType {Direct, ThroughBroker}
    /// ----- Struct -----
    struct Purchase {
        address buyer;
        address seller;
        uint propertyId;
        uint amount;
        bool buyerConfirmed;
        bool sellerConfirmed;
        bool completed;
        bool throughBroker;
    }
    // ----  Mapping -----
    mapping(uint => Purchase) public purchases;

    // --- Constructor ----- 
    constructor(address _propertyRegistry) {
        require(_propertyRegistry != address(0), "Invalid registry address");
        propertyRegistry = _propertyRegistry;

        registry = IPropertyRegistry(_propertyRegistry);

    }
    // --- Functions 

    // check the Property
   function checkProperty(uint _propertyId, RegistrationType _registrationType) 
        public view returns (bool) {

    if (_registrationType == RegistrationType.ThroughBroker) {

        IPropertyRegistry.PropertyRegistaThroughtheBroker memory property =
            registry.getBrokerProperty(_propertyId);

        return property.isListed &&
            property.status == IPropertyRegistry.PropertyStatus.Approved;

    } else {

        IPropertyRegistry.PropertyRegistar memory property =
            registry.getProperty(_propertyId);

        return property.isListed &&
            property.status == IPropertyRegistry.PropertyStatus.Approved;
    }
}
    // Purchase the Property
    function purchaseProperty(uint _propertyId, RegistrationType _registrationType) external payable {
        address seller;

        require(checkProperty(_propertyId, _registrationType), "Property is not approved");
        require(msg.value > 0, "Payment required");
        require(seller != msg.sender, "Cannot buy your own property");

       if (_registrationType == RegistrationType.ThroughBroker) {
        
            IPropertyRegistry.PropertyRegistaThroughtheBroker memory property =
            registry.getBrokerProperty(_propertyId);
            seller = property.propertyOwner;
            require(msg.value >= property.lowestprice && msg.value <= property.highestPrice, "Offer outside price range");

       }else {

             IPropertyRegistry.PropertyRegistar memory property =
            registry.getProperty(_propertyId);
            seller = property.registar_address;
            require( msg.value >= property.lowestprice && msg.value <= property.highestPrice, "Offer outside price range");
       }

        purchases[purchaseID].buyer = msg.sender;
        purchases[purchaseID].seller = seller;
        purchases[purchaseID].propertyId = _propertyId;
        purchases[purchaseID].amount = msg.value;
        purchases[purchaseID].buyerConfirmed = false;
        purchases[purchaseID].sellerConfirmed = false;
        purchases[purchaseID].completed = false;
        purchases[purchaseID].throughBroker =  _registrationType == RegistrationType.ThroughBroker;

        purchaseID++;
    }
}