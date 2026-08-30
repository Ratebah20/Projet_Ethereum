# 4BLOCKC - 2025/2026 - Projet Ethereum : rapport d'expérience

## Qu'est-ce qu'un contrat intelligent ?

Un contrat intelligent est un programme déployé sur une chaîne de blocs, à une adresse, et exécuté par tous les nœuds du réseau. Son code et son état sont publics et immuables : une fois déployé, il ne peut plus être modifié.

On l'appelle « contrat » parce qu'il applique automatiquement des règles convenues à l'avance, sans tiers de confiance : les conditions sont écrites dans le code et la chaîne garantit leur exécution. Toute écriture dans son état passe par une transaction, payée en gaz par l'appelant. Sur Ethereum, ces contrats sont écrits en Solidity et compilés vers le bytecode de l'EVM.

## Environnement mis en place

| Élément | Choix |
|---|---|
| Fournisseur de nœud | RPC public `ethereum-sepolia-rpc.publicnode.com` (voir « problèmes rencontrés ») |
| Portefeuille | Comptes générés localement avec ethers.js, réseau de test Sepolia |
| Faucet | PoW faucet `sepolia-faucet.pk910.de` — 0,307 SepETH minés puis réclamés |
| Outillage | Hardhat, ethers.js, OpenZeppelin, Solidity 0.8.28 |

Trois comptes ont été utilisés :

| Rôle | Adresse |
|---|---|
| Déployeur | `0x368C35f647fC521C1f03290532DF087ee91ebb68` |
| Vendeur (partie 3) | `0x77C6A9141902279199B40Bf9Ca928C76127aF6fA` |
| Acheteur (partie 3) | `0x40Ec372bF8536A13894D4DA8bd19F975B7bC8126` |

![Compte sur Sepolia](captures/01-compte-sepolia.jpg)

## Partie 1 : découverte de l'outillage et des contrats intelligents

Tutoriel « Un Contrat intelligent "Hello World" pour les débutants ».

Le contrat `contracts/HelloWorld.sol` stocke une chaîne `message`, l'initialise dans son constructeur, et expose une fonction `update()` qui la remplace en émettant l'événement `UpdatedMessages`.

Le script `scripts/partie1.js` déploie le contrat, lit le message, appelle `update()` puis relit le message pour vérifier que l'état a bien changé sur la chaîne.

Déploiement réel sur Sepolia — contrat `0x34fcD975f2630e3422a5743a297A89C78324CA6f` :

```
Contrat deploye a l'adresse : 0x34fcD975f2630e3422a5743a297A89C78324CA6f
Message lu                  : Hello World!
Transaction update          : 0x5c92d57f186d9b0d29126c1ea01a29718d9a2a0ac17cbab4be488044b50ae9e9
Nouveau message lu          : Bonjour la blockchain !
```

Etherscan montre la création du contrat puis l'appel `Update` : la valeur lue après la transaction est bien la nouvelle, l'état a donc été modifié sur la chaîne.

![Contrat HelloWorld sur Etherscan](captures/02-partie1-helloworld.jpg)

## Partie 2 : découverte de ERC-20

**Squelette ERC-20** — `contracts/ERC20Basic.sol` implémente l'interface `IERC20` du document « Comprendre le contrat intelligent de jeton ERC-20 » : les trois lectures (`totalSupply`, `balanceOf`, `allowance`), les trois écritures (`transfer`, `approve`, `transferFrom`) et les deux événements (`Transfer`, `Approval`). Les soldes sont tenus dans un `mapping`, les autorisations dans un `mapping` de `mapping`.

**Tutoriel transferts et approbation** — `contracts/DEX.sol` est un mini-échange qui crée son propre jeton au déploiement et en détient tout le stock. Il illustre les deux façons pour un contrat de déplacer des jetons :

- `buy()` reçoit des ether et appelle `transfer()` : le DEX envoie ses propres jetons, il n'a besoin d'aucune autorisation.
- `sell()` déplace les jetons de l'utilisateur vers le DEX avec `transferFrom()` : cela n'est possible que si l'utilisateur a d'abord appelé `approve()` pour autoriser le DEX. C'est le schéma en deux temps propre à ERC-20.

Déploiement réel sur Sepolia — DEX `0x5a609adeB5d4EeAB4C77028DCdBD24C5d11Bb604`, jeton `0x3e8b948a1e1e2CDf9E413c53Ce05cDB2d7E6B328` :

```
Jetons detenus par le DEX : 10.0

--- Achat de 0.01 jeton contre 0.01 ether (transfer) ---
Jetons de l'utilisateur   : 0.01
Jetons detenus par le DEX : 9.99

--- Revente de 0.005 jeton (approve puis transferFrom) ---
Autorisation donnee au DEX: 0.005
Jetons de l'utilisateur   : 0.005
Jetons detenus par le DEX : 9.995
```

Etherscan montre les deux méthodes `Buy` (0,01 ETH envoyés au contrat) et `Sell`, et le solde de 0,005 ETH resté dans le DEX après le rachat.

![Contrat DEX sur Etherscan](captures/03-partie2-dex.jpg)

## Partie 3 : découverte de ERC-721

Tutoriel « Comment implémenter un marché ERC-721 ».

`contracts/ItemToken.sol` est un jeton ERC-721 (OpenZeppelin) : chaque objet est unique et identifié par un numéro. `contracts/Marketplace.sol` est le marché, qui manipule deux jetons : un ERC-721 pour les objets et un ERC-20 pour la monnaie.

- `openTrade()` — le vendeur approuve le marché puis met son objet en vente ; le marché prend l'objet en **séquestre** (il en devient propriétaire), ce qui empêche le vendeur de le vendre deux fois ou de le retirer en cours de transaction.
- `executeTrade()` — l'acheteur approuve le marché en monnaie ERC-20, puis le marché fait les deux mouvements dans la même transaction : la monnaie va au vendeur, l'objet va à l'acheteur. L'échange est donc atomique.
- `cancelTrade()` — seul le vendeur peut annuler une annonce ouverte, ce qui lui rend son objet.

Déploiement réel sur Sepolia — marché `0xC172B4e2Eb0d8F72EfBbB262528FDC2aa8F982d6` :

```
Objet 0 appartient a       : 0x77C6A914...6127aF6fA (vendeur)

--- Mise en vente au prix de 2 jetons (openTrade) ---
Objet 0 appartient a       : 0xC172B4e2...aa8F982d6 (marche = sequestre)
Statut de l'annonce 0      : Open

--- Achat de l'annonce 0 (approve puis executeTrade) ---
Objet 0 appartient a       : 0x40Ec372b...5B7bC8126 (acheteur)
Jetons du vendeur          : 2.0
Jetons de l'acheteur       : 8.0
Statut de l'annonce 0      : Executed
```

Etherscan montre les deux appels `Open Trade` (par le vendeur) puis `Execute Trade` (par l'acheteur), avec les transferts ERC-20 et ERC-721 déclenchés à l'intérieur de cette dernière transaction.

![Contrat Marketplace sur Etherscan](captures/04-partie3-marketplace.jpg)

## Problèmes rencontrés et solutions

| Problème | Solution |
|---|---|
| OpenZeppelin 5 exige Solidity `^0.8.24` : la compilation échoue avec la version 0.7.3 du tutoriel | Compiler tous les contrats en 0.8.28 |
| Erreur `mcopy is only available for Cancun-compatible VMs` | Forcer `evmVersion: "cancun"` dans `hardhat.config.js` |
| `transferFrom` échoue en `openTrade` / `executeTrade` | Normal : il faut d'abord appeler `approve()`. C'est le principe même du modèle ERC-20/721 |
| Alchemy exige des coordonnées bancaires à l'inscription, même pour le plan gratuit | Ne pas créer de compte Alchemy : le déploiement ne nécessite qu'un point d'accès RPC, et il en existe des publics et anonymes pour Sepolia (`ethereum-sepolia-rpc.publicnode.com`) |
| Le faucet Alchemy exige un solde sur le Mainnet | Utiliser le faucet PoW `sepolia-faucet.pk910.de`, qui ne demande ni compte ni carte : on « mine » dans l'onglet puis on réclame |
| La partie 3 a besoin de trois comptes distincts (déployeur, vendeur, acheteur) alors que le réseau de test n'en fournit pas | Générer trois clés privées avec ethers.js, les déclarer dans `hardhat.config.js`, et alimenter les deux autres en gaz avec `scripts/alimenter.js` |
| Les montants de 1 ETH du tutoriel dépassent le solde obtenu au faucet | Ramener l'achat à 0,01 ETH et la revente à 0,005 ETH dans `scripts/partie2.js` |

## Note sur MetaMask et Alchemy

Le guide « Pour bien commencer » propose de passer par un compte Alchemy et un portefeuille MetaMask. Le compte Alchemy a été écarté parce que son inscription réclame des coordonnées bancaires ; un RPC public remplit exactement le même rôle de point d'accès à un nœud. MetaMask n'a pas été nécessaire non plus, les comptes étant générés directement par ethers.js.

Pour retrouver ces comptes dans MetaMask, il suffit d'importer les clés privées du fichier `.env` (« Importer un compte » → clé privée) et de basculer sur le réseau Sepolia. 
## Conclusions

Ces trois parties montrent une progression claire. Le « Hello World » sert surtout à monter l'outillage : sans accès à un nœud et sans ETH de test, rien n'est déployable — l'essentiel de la difficulté est là, pas dans le code. C'est aussi là qu'on découvre que l'écosystème pousse vers des services commerciaux là où le protocole, lui, ne demande qu'un point d'accès RPC et une clé privée.

Les deux parties suivantes montrent que la vraie valeur d'Ethereum n'est pas de stocker des données mais de faire respecter des règles. Le schéma `approve` puis `transferFrom` revient partout : un contrat ne peut jamais se servir tout seul dans le portefeuille d'un utilisateur, il faut une autorisation explicite et bornée. C'est contraignant, mais c'est ce qui rend une place de marché utilisable sans faire confiance à son opérateur.

Le marché ERC-721 en est la démonstration : le séquestre et l'atomicité de la transaction remplacent le tiers de confiance. Personne ne peut être payé sans livrer, ni livrer sans être payé.

Le revers est que tout est définitif et public : un contrat déployé ne se corrige pas, une erreur de logique se paie en fonds perdus, et chaque écriture coûte du gaz. Cela impose une rigueur de développement bien supérieure à celle d'une application classique.
