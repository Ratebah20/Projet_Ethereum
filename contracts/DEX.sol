// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./ERC20Basic.sol";

// 2ième partie : tutoriel « Transferts et approbation de jetons ERC-20
// à partir d'un contrat intelligent Solidity »
contract DEX {

    event Bought(uint256 montant);
    event Sold(uint256 montant);

    IERC20 public token;

    constructor() {
        token = new ERC20Basic();
    }

    function buy() public payable {
        uint256 montantAAcheter = msg.value;
        uint256 soldeDuDex = token.balanceOf(address(this));
        require(montantAAcheter > 0, "Il faut envoyer des ether");
        require(montantAAcheter <= soldeDuDex, "Pas assez de jetons dans le DEX");
        token.transfer(msg.sender, montantAAcheter);
        emit Bought(montantAAcheter);
    }

    function sell(uint256 montant) public {
        require(montant > 0, "Il faut vendre au moins un jeton");
        uint256 autorisation = token.allowance(msg.sender, address(this));
        require(autorisation >= montant, "Verifier l'autorisation (approve)");
        token.transferFrom(msg.sender, address(this), montant);
        payable(msg.sender).transfer(montant);
        emit Sold(montant);
    }
}
