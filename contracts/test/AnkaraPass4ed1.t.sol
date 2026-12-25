// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test, Actor} from "@goodbuild/Test.sol";
import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

interface PaymentObserver { function onFixturePayment() external; }

contract CallbackDollar is ERC20 {
    PaymentObserver private observer;
    uint256 public callbacks;

    constructor() ERC20("Test Dollar", "TEST") {}
    function mint(address to, uint256 amount) external { _mint(to, amount); }
    function observe(PaymentObserver next) external { observer = next; }

    function _update(address from, address to, uint256 amount) internal override {
        super._update(from, to, amount);
        PaymentObserver next = observer;
        if (address(next) != address(0)) {
            delete observer;
            ++callbacks;
            next.onFixturePayment();
        }
    }
}

import {AnkaraPass4ed1} from "../AnkaraPass4ed1.sol";

contract AnkaraPass4ed1Test is Test, PaymentObserver {
    CallbackDollar private gd;
    AnkaraPass4ed1 private app;
    Actor private guest;
    Actor private another;
    bool private nestedBlocked;

    function setUp() public {
        gd = new CallbackDollar();
        app = new AnkaraPass4ed1(gd, address(this));
        guest = newActor();
        another = newActor();
        gd.mint(address(this), 10000 ether);
        gd.mint(address(guest), 10000 ether);
        gd.approve(address(app), 10000 ether);
        
    }

    function testExploitUnauthorizedCall() public {
        app.mint();
        expectRevert(guest, address(app), abi.encodeCall(app.checkIn, (1, address(this))), "only the door crew can check in");
        expectRevert(guest, address(app), abi.encodeWithSignature("withdraw(address)", address(guest)), "only the publisher collects sales");
    }

    function testExploitReentrancy() public {
        gd.observe(this);
        app.mint();
        assertEq(gd.callbacks(), 1, "ERC20 observer ran during payment");
        assertTrue(nestedBlocked, "the nested operation was blocked");
        assertEq(app.totalMinted(), 1, "minted exactly one ticket");
    }

    function onFixturePayment() external {
        require(msg.sender == address(gd));
        try app.mint() {} catch { nestedBlocked = true; }
    }

    function testOwnerIsTheWalletPassedIn() public {
        assertEq(app.owner(), address(this), "the wallet passed in owns the tickets");
        app.mint();
        app.checkIn(1, address(this));
        assertEq(app.admissions(), 1, "the owner checked a holder in");
    }

    
}
