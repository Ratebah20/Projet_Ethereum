// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// 1ère partie : découverte de l'outillage et des contrats intelligents
// Tutoriel « Un Contrat intelligent "Hello World" pour les débutants »
contract HelloWorld {

    event UpdatedMessages(string ancien, string nouveau);

    string public message;

    constructor(string memory messageInitial) {
        message = messageInitial;
    }

    function update(string memory nouveauMessage) public {
        string memory ancienMessage = message;
        message = nouveauMessage;
        emit UpdatedMessages(ancienMessage, nouveauMessage);
    }
}
