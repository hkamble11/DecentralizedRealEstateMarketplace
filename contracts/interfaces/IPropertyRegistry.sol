// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

interface IPropertyRegistry {

    // Enum ----
    enum PropertyStatus {Pending,Approved, Rejected }

    // struct --- 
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
    struct PropertyRegistaThroughtheBroker {
        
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

    // ---- Functions ----- 
    function getProperty(uint property_id) external view returns (PropertyRegistar memory);

    function getBrokerProperty(uint property_id)external view returns (PropertyRegistaThroughtheBroker memory);



}