// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title VulnerableBank
 * @dev A simple bank contract that relies on address(this).balance for security checks
 * This can be exploited by force-feeding ETH to break the balance invariant
 */
contract VulnerableBank {
    mapping(address => uint256) public deposits;
    uint256 public totalDeposits;
    
    event Deposit(address indexed user, uint256 amount);
    event Withdrawal(address indexed user, uint256 amount);
    
    /**
     * @dev Users can deposit ETH
     */
    function deposit() external payable {
        require(msg.value > 0, "Must deposit something");
        
        deposits[msg.sender] += msg.value;
        totalDeposits += msg.value;
        
        emit Deposit(msg.sender, msg.value);
    }
    
    /**
     * @dev
     */
    function isBalanced() public view returns (bool) {
        // This assumes address(this).balance equals the sum of all deposits
        return address(this).balance == totalDeposits;
    }
    
    /**
     * @dev Users can withdraw their deposits
     */
    function withdraw(uint256 amount) external {
        require(deposits[msg.sender] >= amount, "Insufficient balance");
        
        require(isBalanced(), "Contract accounting is unbalanced - withdrawals suspended");
        
        deposits[msg.sender] -= amount;
        totalDeposits -= amount;
        
        (bool success, ) = msg.sender.call{value: amount}("");
        require(success, "Transfer failed");
        
        emit Withdrawal(msg.sender, amount);
    }
    
    /**
     * @dev Get total amount that should be deposited according to internal accounting
     */
    function getTotalDeposits() public view returns (uint256) {
        return totalDeposits;
    }
    
    /**
     * @dev Get actual contract balance
     */
    function getContractBalance() public view returns (uint256) {
        return address(this).balance;
    }
    
    /**
     * @dev Get user's deposit balance
     */
    function getBalance(address user) public view returns (uint256) {
        return deposits[user];
    }
    
    /**
     * @dev Check the balance discrepancy
     */
    function getBalanceDiscrepancy() public view returns (int256) {
        return int256(address(this).balance) - int256(totalDeposits);
    }
}

