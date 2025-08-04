// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

contract allowancewallet {
    error ZeroAmount();
    error InsufficientAmount();
    error IssueInTrasfer();

    mapping(address => uint256) public balances;
    mapping(address => mapping(address => uint256)) public allowances;
    uint256 public total;

    function deposit() public payable {
        if (msg.value == 0) {
            revert ZeroAmount();
        }

        if (msg.value < 0.0001 ether) {
            revert InsufficientAmount();
        }

        balances[msg.sender] += msg.value;
        total += msg.value;
    }

    function withdraw(uint256 amount) public {
        if (amount == 0) {
            revert ZeroAmount();
        }

        if (amount < 0.0001 ether) {
            revert InsufficientAmount();
        }

        if (balances[msg.sender] < amount) {
            revert InsufficientAmount();
        }

        balances[msg.sender] -= amount;
        total -= amount;

        (bool success,) = msg.sender.call{value: amount}("");
        if (!success) {
            revert IssueInTrasfer();
        }
    }

    function approve(address spender, uint256 amount) public {
        if (amount < 0.0001 ether) {
            revert InsufficientAmount();
        }

        allowances[msg.sender][spender] = amount;
    }

    function withdrawFrom(address owner, uint256 amount) public {
        if (balances[owner] < amount) {
            revert InsufficientAmount();
        }

        if (allowances[owner][msg.sender] < amount) {
            revert InsufficientAmount();
        }

        allowances[owner][msg.sender] -= amount;
        balances[owner] -= amount;

        (bool success,) = msg.sender.call{value: amount}("");
        if (!success) {
            revert IssueInTrasfer();
        }
    }
}
