// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test, console2} from "forge-std/Test.sol";
import {Game} from "../../src/Game.sol";
import {StdCheats} from "./Utils/Cheats.sol";

contract GameInv is Test {
    Game public game;

    address public deployer;
    address public player1;
    address public player2;
    address public player3;
    address public maliciousActor;

    // Initial game parameters for testing
    uint256 public constant INITIAL_CLAIM_FEE = 0.1 ether; // 0.1 ETH
    uint256 public constant GRACE_PERIOD = 1 days; // 1 day in seconds
    uint256 public constant FEE_INCREASE_PERCENTAGE = 10; // 10%
    uint256 public constant PLATFORM_FEE_PERCENTAGE = 5; // 5%
    uint256 public ghost_platformFeesBalance;
    uint256 public roundAccumulator;
    mapping(address user => uint256 claimCount) ghost_playerClaimCount;
    address[] public ghost_players;
    uint public ghost_totalClaim;

    StdCheats cheats = StdCheats(0x7109709ECfa91a80626fF3989D68f67F5b1DD12D);

    constructor() {
        game = new Game(INITIAL_CLAIM_FEE, GRACE_PERIOD, FEE_INCREASE_PERCENTAGE, PLATFORM_FEE_PERCENTAGE);
    }

    function gameClaimThrone(address user, uint256 ethAmount) public payable {
        vm.startPrank(user);
        address previousKing = game.currentKing();
        uint256 previousClaimFee = game.claimFee();
        uint256 expectedFee = (ethAmount * game.platformFeePercentage()) / 100;
        ghost_platformFeesBalance += expectedFee;
        require(ethAmount >= game.claimFee());

        game.claimThrone{value: ethAmount}();
        ghost_playerClaimCount[user] += 1;
        ghost_totalClaim += 1;
        ghost_players.push(user);

        assert(game.currentKing() != previousKing);
        uint256 explectedClaimFee = previousClaimFee + (previousClaimFee * game.feeIncreasePercentage()) / 100;

        assert(game.claimFee() == explectedClaimFee);
        vm.stopPrank();
    }

    function game_playerClaimCount() public {
        for (uint i = 0; i< ghost_players.length; i++) {
            address player = ghost_players[i];
            uint expectedCount = ghost_playerClaimCount[player];
            ghost_totalClaim += game.playerClaimCount(player);
            assert(game.playerClaimCount(player) == expectedCount);
        }

        assert(game.totalClaims() == ghost_totalClaim);
    }

    function game_platformFeeBalance() public {
        require(game.gameEnded());
        require(game.gameRound() > 1);
        assert(roundAccumulator == ghost_platformFeesBalance);
    }

    function resetGame() public {
        game.resetGame();
    }

    function game_claimThrone() public {
        game.claimThrone();
        roundAccumulator += game.platformFeesBalance();
    }

    function game_declareWinner() public {
        game.declareWinner();
        roundAccumulator += game.platformFeesBalance();
    }

    function game_resetGame() public {
        game.resetGame();
    }

    function game_transferOwnership(address newOwner) public {
        game.transferOwnership(newOwner);
    }

    function game_updateClaimFeeParameters(uint256 _newInitialClaimFee, uint256 _newFeeIncreasePercentage) public {
        game.updateClaimFeeParameters(_newInitialClaimFee, _newFeeIncreasePercentage);
    }

    function game_updateGracePeriod(uint256 _newGracePeriod) public {
        game.updateGracePeriod(_newGracePeriod);
    }

    function game_updatePlatformFeePercentage(uint256 _newPlatformFeePercentage) public {
        game.updatePlatformFeePercentage(_newPlatformFeePercentage);
    }

    function game_withdrawPlatformFees() public {
        game.withdrawPlatformFees();
    }

    function game_withdrawWinnings() public {
        game.withdrawWinnings();
    }
}
