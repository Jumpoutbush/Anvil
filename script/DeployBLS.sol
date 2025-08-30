// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import { BLS } from "../src/BLS.sol";

contract DeployBLS {
    BLS bls;

    constructor() {
        bls = new BLS();
    }

    function getContractAddress() public view returns (address) {
        return address(bls);
    }

    function run() public view returns (address) {
        return address(bls);
    }
}
