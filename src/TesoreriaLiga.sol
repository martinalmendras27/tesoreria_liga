// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract TesoreriaLiga {
    
    // variables de configuracion
    address public immutable ADMIN;
    uint256 public immutable CUOTA;
    uint256 public immutable MAX_CUPOS;
    uint256 public immutable FECHA_LIMITE;

    bool public emergenciaActivada;
    uint256 public equiposInscritos;

    struct Equipo {
        string nombre;
        bool estaInscrito;
    }

    mapping(address => Equipo) public liga;
    address[] public direccionesEquipos;

    // setup inicial del contrato
    constructor(uint256 _cuotaETH, uint256 _maxCupos, uint256 _diasParaCierre) {
        ADMIN = msg.sender;
        CUOTA = _cuotaETH;
        MAX_CUPOS = _maxCupos;
        FECHA_LIMITE = block.timestamp + (_diasParaCierre * 1 days);
        emergenciaActivada = false;
        equiposInscritos = 0;
    }

    // funcion para que los equipos paguen su cupo
    function inscribirEquipo(string memory _nombreEquipo) public payable {
        require(!emergenciaActivada, "El torneo esta pausado/cancelado.");
        require(block.timestamp <= FECHA_LIMITE, "El plazo de inscripcion ya cerro.");
        require(equiposInscritos < MAX_CUPOS, "Ya no quedan cupos disponibles.");
        require(!liga[msg.sender].estaInscrito, "Tu billetera ya inscribio a un equipo.");
        require(msg.value >= CUOTA, "No enviaste suficiente ETH para la cuota.");

        liga[msg.sender] = Equipo({
            nombre: _nombreEquipo,
            estaInscrito: true
        });

        direccionesEquipos.push(msg.sender);
        equiposInscritos++;

        // devolver el vuelto automatico si mandaron de mas
        uint256 vuelto = msg.value - CUOTA;
        if (vuelto > 0) {
            payable(msg.sender).transfer(vuelto);
        }
    }

    // para bajarse antes de que cierre el plazo
    function retirarseYRecuperarPlata() public {
        require(!emergenciaActivada, "El torneo esta pausado/cancelado.");
        require(block.timestamp <= FECHA_LIMITE, "El plazo ya cerro, no puedes bajarte.");
        require(liga[msg.sender].estaInscrito, "Tu billetera no esta inscrita.");

        liga[msg.sender].estaInscrito = false;
        equiposInscritos--;
        payable(msg.sender).transfer(CUOTA);
    }

    modifier soloAdmin() {
        require(msg.sender == ADMIN, "No eres el administrador de la liga.");
        _;
    }

    // boton de panico
    function activarEmergencia() public soloAdmin {
        emergenciaActivada = true;
    }

    function retiroPorEmergencia() public {
        require(emergenciaActivada, "No hay emergencia activa.");
        require(liga[msg.sender].estaInscrito, "No estas inscrito.");

        liga[msg.sender].estaInscrito = false;
        payable(msg.sender).transfer(CUOTA);
    }

    // cobrar lo recaudado (solo admin, despues del cierre)
    function retirarFondosLiga() public soloAdmin {
        require(block.timestamp > FECHA_LIMITE, "Aun no se cierra el plazo de inscripcion.");
        require(!emergenciaActivada, "Torneo cancelado, los equipos estan retirando su plata.");
        
        uint256 pozoTotal = address(this).balance;
        require(pozoTotal > 0, "No hay fondos en el contrato.");

        payable(ADMIN).transfer(pozoTotal);
    }
}
