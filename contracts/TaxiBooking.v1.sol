// SPDX-License-Identifier: MIT 
pragma solidity ^0.8.0;


contract TaxiBooking {
	
	// Contract Administrator address 
    	public owner;

    	// Ride Lifecycle States (DP-1 State Machine)
    	enum RideStatus { Requested, Accepted, Completed, Cancelled }

    	// Struct storing ride details (DP-3 Data Structure) 
    	struct Ride { 
        	uint id; 
        	address payable passenger; 
        	address payable driver; 
        	string destination; 
        	uint fare; 
        	RideStatus status;
	}

	// State Variables & Inventory Mapping 
    	mapping(uint => Ride) public rides;
	uint public rideCount;
	
	// Events for off-chain auditing and real-time notifications 
	event RideRequested(uint256 indexed rideId, address indexed passenger, string destination, uint256 fare); 
	event RideAccepted(uint256 indexed rideId, address indexed driver); 
	event RideCompleted(uint256 indexed rideId, address indexed driver, uint256 fare); 
	event RideCancelled(uint256 indexed rideId, address indexed passenger, uint256 refundAmount); 

	// Modifier restricting actions exclusively to the platform administrator 
	modifier onlyOwner() { 
		require(msg.sender == owner, "Only the owner can perform this action."); 
		_; 
	}

	// Constructor executed upon deployment 
	constructor() { 
		owner = msg.sender; 
	}


    











}
