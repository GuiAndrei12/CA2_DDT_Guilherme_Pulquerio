// SPDX-License-Identifier: MIT 
pragma solidity ^0.8.0;


contract TaxiBooking { 
    // Contract Administrator address 
    public owner;

    // Ride Lifecycle States (DP-1 State Machine)
    enum RideStatus { Requested, Accepted, Completed, Cancelled }

    // Struct storing ride details (DP-3 Data Structure) 
    struct Ride { 
        uint256 id; 
        address payable passenger; 
        address payable driver; 
        string destination; 
        uint256 fare; 
        RideStatus status;
    }

    // State Variables & Inventory Mapping 
    uint256 public rideCount; 
    mapping(uint256 => Ride) public rides;











}
