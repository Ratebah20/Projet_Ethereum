// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";

// 3ième partie : les objets vendus sur le marché sont des jetons ERC-721
contract ItemToken is ERC721 {

    uint256 public compteur;

    constructor() ERC721("ItemToken", "ITM") {}

    function mint(address proprietaire) public returns (uint256) {
        uint256 identifiant = compteur;
        _safeMint(proprietaire, identifiant);
        compteur = compteur + 1;
        return identifiant;
    }
}
