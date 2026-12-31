// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "./interfaces/IPropertyRegistry.sol";

contract OwnershipTransfer {

    IPropertyRegistry public registry;

    // State Variables
    address public propertyRegistry;
    uint public purchaseID;

    // Enum
    enum RegistrationType { Direct, ThroughBroker }

    // Structs
    struct Purchase {
        address buyer;
        address seller;
        uint propertyId;
        uint amount;
        bool buyerConfirmed;
        bool sellerConfirmed;
        bool brokerConfirmed;

        bool completed;
        bool throughBroker;
    }

    struct Reserve {
        address _reserverAddress;
        uint duration;
        bool isReserve;
    }
    // Mappings
    mapping(uint => Purchase) public purchases;
    mapping(RegistrationType => mapping(uint => Reserve)) public reserveProperty;
    // Constructor
    constructor(address _propertyRegistry) {
        require(_propertyRegistry != address(0), "Invalid registry address");
        propertyRegistry = _propertyRegistry;
        registry = IPropertyRegistry(_propertyRegistry);
    }
    // Check Property
    function checkProperty( uint _propertyId,RegistrationType _registrationType ) public view returns (bool) {
        if (_registrationType == RegistrationType.ThroughBroker) {
            IPropertyRegistry.PropertyRegistaThroughtheBroker memory property =
                registry.getBrokerProperty(_propertyId);
            return property.isListed &&
                property.status == IPropertyRegistry.PropertyStatus.Approved;
        } else {
            IPropertyRegistry.PropertyRegistar memory property = registry.getProperty(_propertyId);
            return property.isListed &&
                property.status == IPropertyRegistry.PropertyStatus.Approved;
        }
    }

    // Reservation Mechanism
    function reservePropertyForPurchase( uint _propertyId, RegistrationType _registrationType ) external {
        require( checkProperty(_propertyId, _registrationType), "Property is not available" );
            Reserve storage reserve = reserveProperty[_registrationType][_propertyId];
        if (reserve.isReserve) {
             if (block.timestamp >= reserve.duration) {reserve.isReserve = false;}
        }
        require(!reserve.isReserve, "Property already reserved");
            reserve._reserverAddress = msg.sender;
            reserve.duration = block.timestamp + 300;
            reserve.isReserve = true;
    }

    // Purchase Property
    function purchaseProperty(uint _propertyId, RegistrationType _registrationType) external payable {
        address seller;
        require(checkProperty(_propertyId, _registrationType), "Property is not approved"  );

        require(msg.value > 0, "Payment required");

        if (_registrationType == RegistrationType.ThroughBroker) {
                IPropertyRegistry.PropertyRegistaThroughtheBroker memory property =
                registry.getBrokerProperty(_propertyId);
                seller = property.propertyOwner;
            require(msg.value >= property.lowestprice && msg.value <= property.highestPrice,"Offer outside price range" );
        } else {

                IPropertyRegistry.PropertyRegistar memory property = registry.getProperty(_propertyId);
                seller = property.registar_address;
                require(msg.value >= property.lowestprice && msg.value <= property.highestPrice, "Offer outside price range" );

             }
                require(seller != msg.sender, "Cannot buy your own property");
                Reserve storage reserve = reserveProperty[_registrationType][_propertyId];
                require( reserve.isReserve && reserve._reserverAddress == msg.sender && block.timestamp < reserve.duration, "No active reservation");

        // Store Purchase Details
            purchases[purchaseID].buyer = msg.sender;
            purchases[purchaseID].seller = seller;
            purchases[purchaseID].propertyId = _propertyId;
            purchases[purchaseID].amount = msg.value;
            purchases[purchaseID].buyerConfirmed = false;
            purchases[purchaseID].sellerConfirmed = false;
            purchases[purchaseID].completed = false;
            purchases[purchaseID].brokerConfirmed = false;
            purchases[purchaseID].throughBroker = _registrationType == RegistrationType.ThroughBroker;

        // Consume Reservation 
            reserve.isReserve = false;
            purchaseID++;
    }

    //  - - - - -Buyer Confirmation
        function buyerConfirmation(uint _purchaseId) external {
            require(_purchaseId < purchaseID, "Purchase does not exist");
            require(purchases[_purchaseId].buyer == msg.sender, "Not the buyer");
            require(!purchases[_purchaseId].completed, "Purchase already completed");

            purchases[_purchaseId].buyerConfirmed = true;
        }

    //  - - - - - Seller Confirmation
        function sellerConfirmation(uint _purchaseId) external {
            require(_purchaseId < purchaseID, "Purchase does not exist");
            require(purchases[_purchaseId].seller == msg.sender, "Not the seller");
            require(purchases[_purchaseId].buyerConfirmed, "Buyer has not confirmed");
            require(!purchases[_purchaseId].completed, "Purchase already completed");

            purchases[_purchaseId].sellerConfirmed = true;
        }

    //  - - - - Broker Confirmation
    // Broker Confirmation
function brokerConfirmation(uint _purchaseId) external {
        require(_purchaseId < purchaseID, "Purchase does not exist");

        Purchase storage purchase = purchases[_purchaseId];

        require(purchase.throughBroker, "Not a broker purchase");
        require(!purchase.completed, "Purchase already completed");
        require(!purchase.brokerConfirmed, "Broker already confirmed");

        IPropertyRegistry.PropertyRegistaThroughtheBroker memory property =
            registry.getBrokerProperty(purchase.propertyId);

        require(
            msg.sender == property.brokerAddress_1 ||
            msg.sender == property.brokerAddress_2,
            "Not an assigned broker"
        );

        purchase.brokerConfirmed = true;
    }

    // --- 
    function completePurchase(uint _purchaseId) external {

        require(_purchaseId < purchaseID, "Purchase does not exist");

        Purchase storage purchase = purchases[_purchaseId];

        require(!purchase.completed, "Purchase already completed");

        require(
            purchase.buyerConfirmed && purchase.sellerConfirmed,
            "Buyer and seller must confirm"
        );

        if (purchase.throughBroker) {
            require(purchase.brokerConfirmed, "Broker approval required");
        }

        purchase.completed = true; 
    }

    // 
}