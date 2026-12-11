// SPDX-License-Identifier: MIT 
pragma solidity ^0.8.0;


contract TaxiBooking {
	
	// Contract Administrator address 
    	address public owner;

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

	
	
	/**
	* @dev Step 1: Passenger requests a ride and deposits fare into contract escrow.
	* @param _destination String description of the trip destination.
	*/

	function requestRide(string memory _destination) public payable {
		require(msg.value > 0, "Fare payment must be greater than zero.");
		
		rideCount++; 
		rides[rideCount] = Ride({ 
			id: rideCount, 
			passenger: payable(msg.sender), 
			driver: payable(address(0)), 
			destination: _destination, 
			fare: msg.value, 
			status: RideStatus.Requested 
		});
    
		emit RideRequested(rideCount, msg.sender, _destination, msg.value); 
	}


	
	/**
	* @dev Step 2: Driver accepts an available ride request.
	* @param _rideId Unique identifier of the ride.
	*/

	function acceptRide(uint256 _rideId) public { 
		require(_rideId > 0 && _rideId <= rideCount, "Invalid ride ID."); 
		Ride storage ride = rides[_rideId];

		require(ride.status == RideStatus.Requested, "Ride is not available for acceptance."); 
		require(msg.sender != ride.passenger, "Passenger cannot accept their own ride.");

		ride.driver = payable(msg.sender); 
		ride.status = RideStatus.Accepted; 

		emit RideAccepted(_rideId, msg.sender); 
	}


	
	/**
	* @dev Step 3: Driver completes the ride and receives payment from escrow.
	* Follows the Checks-Effects-Interactions (CEI) security pattern.
	* @param _rideId Unique identifier of the ride.
	*/

	function completeRide(uint256 _rideId) public { 
		require(_rideId > 0 && _rideId <= rideCount, "Invalid ride ID."); 
		Ride storage ride = rides[_rideId];
	
		require(ride.status == RideStatus.Accepted, "Ride is not in progress."); 
		require(msg.sender == ride.driver, "Only the assigned driver can complete this ride.");

		uint256 paymentAmount = ride.fare;

		// Effect: Update contract state before external interaction (CEI Pattern) 
		ride.status = RideStatus.Completed; 

		// Interaction: Safely disburse escrow funds to driver wallet 
		(bool success, ) = ride.driver.call{value: paymentAmount}(""); 
		require(success, "Payment transfer to driver failed."); 

		emit RideCompleted(_rideId, ride.driver, paymentAmount); 
	}


	
	/**
	* @dev Step 4: Passenger cancels an unaccepted ride request and receives full refund.
	* Follows the Checks-Effects-Interactions (CEI) security pattern.
	* @param _rideId Unique identifier of the ride.
	*/

	function cancelRide(uint256 _rideId) public { 
		require(_rideId > 0 && _rideId <= rideCount, "Invalid ride ID.");
		Ride storage ride = rides[_rideId];

		require(ride.status == RideStatus.Requested, "Cannot cancel: ride already accepted or completed."); 
		require(msg.sender == ride.passenger, "Only the requesting passenger can cancel this ride."); 

		uint256 refundAmount = ride.fare;

		// Effect: Update contract state before external interaction 
		ride.status = RideStatus.Cancelled;

		// Interaction: Refund escrow funds to passenger wallet 
		(bool success, ) = ride.passenger.call{value: refundAmount}(""); 
		require(success, "Refund transfer to passenger failed."); 

		emit RideCancelled(_rideId, ride.passenger, refundAmount); 
	}


	
	
	/**
	* @dev Read-only view function to inspect ride details without gas fees.
	* @param _rideId Unique identifier of the ride.
	*/

	function getRideDetails(uint256 _rideId) public view returns ( 
		address passenger, 
		address driver, 
		string memory destination, 
		uint256 fare, 
		RideStatus status
	){
		require(_rideId > 0 && _rideId <= rideCount, "Invalid ride ID."); 
		Ride memory ride = rides[_rideId]; 
		return (ride.passenger, ride.driver, ride.destination, ride.fare, ride.status); 
	}

	
}
