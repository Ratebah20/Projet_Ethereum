// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// 2ième partie : découverte de ERC-20
// Squelette de code proposé en fin du document
// « Comprendre le contrat intelligent de jeton ERC-20 »
interface IERC20 {
    function totalSupply() external view returns (uint256);
    function balanceOf(address compte) external view returns (uint256);
    function allowance(address proprietaire, address depensier) external view returns (uint256);
    function transfer(address destinataire, uint256 montant) external returns (bool);
    function approve(address depensier, uint256 montant) external returns (bool);
    function transferFrom(address source, address destinataire, uint256 montant) external returns (bool);

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
}

contract ERC20Basic is IERC20 {

    string public constant name = "ERC20Basic";
    string public constant symbol = "BSC";
    uint8 public constant decimals = 18;

    mapping(address => uint256) soldes;
    mapping(address => mapping(address => uint256)) autorisations;

    uint256 totalSupply_ = 10 ether;

    constructor() {
        soldes[msg.sender] = totalSupply_;
    }

    function totalSupply() public view override returns (uint256) {
        return totalSupply_;
    }

    function balanceOf(address compte) public view override returns (uint256) {
        return soldes[compte];
    }

    function allowance(address proprietaire, address depensier) public view override returns (uint256) {
        return autorisations[proprietaire][depensier];
    }

    function transfer(address destinataire, uint256 montant) public override returns (bool) {
        require(montant <= soldes[msg.sender], "Solde insuffisant");
        soldes[msg.sender] = soldes[msg.sender] - montant;
        soldes[destinataire] = soldes[destinataire] + montant;
        emit Transfer(msg.sender, destinataire, montant);
        return true;
    }

    function approve(address depensier, uint256 montant) public override returns (bool) {
        autorisations[msg.sender][depensier] = montant;
        emit Approval(msg.sender, depensier, montant);
        return true;
    }

    function transferFrom(address source, address destinataire, uint256 montant) public override returns (bool) {
        require(montant <= soldes[source], "Solde insuffisant");
        require(montant <= autorisations[source][msg.sender], "Autorisation insuffisante");
        soldes[source] = soldes[source] - montant;
        autorisations[source][msg.sender] = autorisations[source][msg.sender] - montant;
        soldes[destinataire] = soldes[destinataire] + montant;
        emit Transfer(source, destinataire, montant);
        return true;
    }
}
