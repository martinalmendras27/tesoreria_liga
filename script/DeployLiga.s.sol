// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/TesoreriaLiga.sol";

contract DeployLiga is Script {
    function run() external {
        // Lee la llave privada de tu archivo oculto .env
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        // Abre la billetera para firmar la transaccion
        vm.startBroadcast(deployerPrivateKey);

        // Lanza el contrato configurando: 0.01 ETH, 16 cupos, 14 dias de plazo
        new TesoreriaLiga(0.01 ether, 16, 14);

        vm.stopBroadcast();
    }
}
