// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

import {GoodNFT} from "./goodbuild/GoodNFT.sol";

error CredentialIsNonTransferable();

abstract contract CampusCredential is GoodNFT {
    mapping(address => uint256) public credentialOf;

    // owner_ is the person's own wallet, never msg.sender: the daily contract deploys this with CREATE2.
    constructor(string memory name_, string memory symbol_, IERC20 token_, uint256 price_, uint256 cap_, address owner_)
        GoodNFT(name_, symbol_, token_, price_, cap_, 1, "", owner_) {}

    function _update(address to, uint256 id, address auth) internal virtual override returns (address) {
        if (!(_ownerOf(id) == address(0) && to != address(0))) revert CredentialIsNonTransferable();
        address from = super._update(to, id, auth);
        credentialOf[to] = id;
        return from;
    }
}

error TicketHolderMismatchOrUsed();

contract AnkaraPass4ed1 is CampusCredential {
    struct Entry {
        uint256 id;
        string title;
        address person;
        uint256 amount;
        uint8 state;
    }

    mapping(uint256 => bool) public checkedIn;
    uint256 public admissions;

    event CheckedIn(uint256 indexed id, address indexed holder);

    constructor(IERC20 gd_, address owner_) CampusCredential("Ankara Pass", "STUDIO", gd_, 300 ether, 60, owner_) {}

    function checkIn(uint256 id, address holder) external onlyOwner {
        if (!(ownerOf(id) == holder && !checkedIn[id])) revert TicketHolderMismatchOrUsed();
        checkedIn[id] = true;
        ++admissions;
        emit CheckedIn(id, holder);
    }

    function dashboard(address user) external view returns (uint256[4] memory m, Entry[] memory rows) {
        m = [maxSupply - totalMinted, admissions, price, user == owner() ? uint256(1) : 0];
        uint256 id = credentialOf[user];
        rows = new Entry[](id > 0 ? 1 : 0);
        if (id > 0) rows[0] = Entry(id, "LT2 screening", user, price, checkedIn[id] ? 1 : 0);
    }
}
