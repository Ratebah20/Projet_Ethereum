// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/IERC721.sol";
import "./ERC20Basic.sol";

// 3ième partie : découverte de ERC-721
// Tutoriel « Comment implémenter un marché ERC-721 »
contract Marketplace {

    event TradeStatusChange(uint256 annonce, bytes32 statut);

    IERC20 currencyToken;
    IERC721 itemToken;

    struct Trade {
        address vendeur;
        uint256 objet;
        uint256 prix;
        bytes32 statut;
    }

    mapping(uint256 => Trade) public trades;
    uint256 public tradeCounter;

    constructor(address _currencyToken, address _itemToken) {
        currencyToken = IERC20(_currencyToken);
        itemToken = IERC721(_itemToken);
        tradeCounter = 0;
    }

    function getTrade(uint256 _trade) public view returns (address, uint256, uint256, bytes32) {
        Trade memory trade = trades[_trade];
        return (trade.vendeur, trade.objet, trade.prix, trade.statut);
    }

    function openTrade(uint256 _objet, uint256 _prix) public {
        itemToken.transferFrom(msg.sender, address(this), _objet);
        trades[tradeCounter] = Trade({
            vendeur: msg.sender,
            objet: _objet,
            prix: _prix,
            statut: "Open"
        });
        tradeCounter = tradeCounter + 1;
        emit TradeStatusChange(tradeCounter - 1, "Open");
    }

    function executeTrade(uint256 _trade) public {
        Trade memory trade = trades[_trade];
        require(trade.statut == "Open", "L'annonce n'est pas ouverte");
        currencyToken.transferFrom(msg.sender, trade.vendeur, trade.prix);
        itemToken.transferFrom(address(this), msg.sender, trade.objet);
        trades[_trade].statut = "Executed";
        emit TradeStatusChange(_trade, "Executed");
    }

    function cancelTrade(uint256 _trade) public {
        Trade memory trade = trades[_trade];
        require(msg.sender == trade.vendeur, "Seul le vendeur peut annuler");
        require(trade.statut == "Open", "L'annonce n'est pas ouverte");
        itemToken.transferFrom(address(this), trade.vendeur, trade.objet);
        trades[_trade].statut = "Cancelled";
        emit TradeStatusChange(_trade, "Cancelled");
    }
}
