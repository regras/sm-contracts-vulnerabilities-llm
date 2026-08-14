/*
 * @article: https://blog.positive.com/predicting-random-numbers-in-ethereum-smart-contracts-e5358c6b8620
 * @source: https://etherscan.io/address/0xa65d59708838581520511d98fb8b5d1f76a96cad#code
 * @vulnerable_at_lines: 17,19,21
 * @author: -
 */

 pragma solidity ^0.4.9;

library x004 {
	// returns random number from 0 to 51
	// let's say 'value' % 4 means suit (0 - Hearts, 1 - Spades, 2 - Diamonds, 3 - Clubs)
	//			 'value' / 4 means: 0 - King, 1 - Ace, 2 - 10 - pip values, 11 - Jacket, 12 - Queen

	function x024(address x049, uint8 x020) internal returns (uint8) {
		// <yes> <report> BAD_RANDOMNESS
		uint x015 = block.number;
		// <yes> <report> BAD_RANDOMNESS
		uint timestamp = block.timestamp;
		// <yes> <report> BAD_RANDOMNESS
		return uint8(uint256(keccak256(block.blockhash(x015), x049, x020, timestamp)) % 52);
	}

	function x058(uint8 x019, bool x042) internal constant returns (uint8) {
		uint8 value = x019 / 4;
		if (value == 0 || value == 11 || value == 12) { // Face x021
			return 10;
		}
		if (value == 1 && x042) { // Ace is worth 11
			return 11;
		}
		return value;
	}

	function x041(uint8 x019) internal constant returns (bool) {
		return x019 / 4 == 1;
	}

	function x043(uint8 x019) internal constant returns (bool) {
		return x019 / 4 == 10;
	}
}


contract x002 {
	using x004 for *;

	uint public x046 = 50 finney; // 0.05 eth
	uint public x045 = 5 ether;

	uint8 x001 = 21;

  enum x006 { x010, x011, x012, x008 }

	struct x005 {
		address x049; // address игрока
		uint x016; // стывка

		uint8[] x035; // карты диллера
		uint8[] x050; // карты игрока

		x006 x057; // состояние
		uint8 x022;
	}

	mapping (address => x005) public x028;

	modifier x027() {
		if (x028[msg.sender].x049 == 0 || x028[msg.sender].x057 != x006.x010) {
			throw; // x026 doesn't exist or already finished
		}
		x013;
	}

	event x003(
        bool x044,
        uint8 x014
    );

    event x007(
    	uint8 x036,
    	uint8 x037,
    	uint8 x051,
    	uint8 x052
    );

    event x009(
    	uint8 value
    );

	function x002() {

	}

	function () payable {

	}

	// starts a new x026
	function x024() public payable {
		if (x028[msg.sender].x049 != 0 && x028[msg.sender].x057 == x006.x010) {
			throw; // x026 is already going on
		}

		if (msg.value < x046 || msg.value > x045) {
			throw; // incorrect x016
		}

		uint8[] memory x035 = new uint8[](1);
		uint8[] memory x050 = new uint8[](2);

		// x024 the x021
		x050[0] = x004.x024(msg.sender, 0);
		x003(true, x050[0]);
		x035[0] = x004.x024(msg.sender, 1);
		x003(false, x035[0]);
		x050[1] = x004.x024(msg.sender, 2);
		x003(true, x050[1]);

		x028[msg.sender] = x005({
			x049: msg.sender,
			x016: msg.value,
			x035: x035,
			x050: x050,
			x057: x006.x010,
			x022: 3
		});

		x023(x028[msg.sender], false);
	}

	// deals one more x019 to the x049
	function x034() public x027 {
		uint8 x048 = x028[msg.sender].x022;
		x028[msg.sender].x050.push(x004.x024(msg.sender, x048));
		x028[msg.sender].x022 = x048 + 1;
		x003(true, x028[msg.sender].x050[x028[msg.sender].x050.length - 1]);
		x023(x028[msg.sender], false);
	}

	// finishes the x026
	function x056() public x027 {

		var (x036, x037) = x018(x028[msg.sender].x035);

		while (x037 < 17) {
			uint8 x048 = x028[msg.sender].x022;
			uint8 x047 = x004.x024(msg.sender, x048);
			x028[msg.sender].x035.push(x047);
			x028[msg.sender].x022 = x048 + 1;
			x037 += x004.x058(x047, true);
			x003(false, x047);
		}

		x023(x028[msg.sender], true);
	}

	// @param x025 - whether to finish the x026 or not (in case of Blackjack the x026 finishes anyway)
	function x023(x005 x026, bool x025) private {
		// calculate house x054
		var (x036, x037) = x018(x026.x035);
		// calculate x049 x054
		var (x051, x052) = x018(x026.x050);

		x007(x036, x037, x051, x052);

		if (x037 == x001 || x036 == x001) {
			if (x051 == x001 || x052 == x001) {
				// TIE
				if (!msg.sender.send(x026.x016)) throw; // return x016 to the x049
				x028[msg.sender].x057 = x006.x012; // finish the x026
				return;
			} else {
				// HOUSE WON
				x028[msg.sender].x057 = x006.x008; // simply finish the x026
				return;
			}
		} else {
			if (x051 == x001 || x052 == x001) {
				// PLAYER WON
				if (x026.x050.length == 2 && (x004.x043(x026.x050[0]) || x004.x043(x026.x050[1]))) {
					// Natural blackjack => return x2.5
					if (!msg.sender.send((x026.x016 * 5) / 2)) throw; // send prize to the x049
				} else {
					// Usual blackjack => return x2
					if (!msg.sender.send(x026.x016 * 2)) throw; // send prize to the x049
				}
				x028[msg.sender].x057 = x006.x011; // finish the x026
				return;
			} else {

				if (x051 > x001) {
					// BUST, HOUSE WON
					x009(1);
					x028[msg.sender].x057 = x006.x008; // finish the x026
					return;
				}

				if (!x025) {
					return; // continue the x026
				}

                // недобор
				uint8 x053 = 0;
				uint8 x038 = 0;

				// x049 decided to finish the x026
				if (x052 > x001) {
					if (x051 > x001) {
						// HOUSE WON
						x028[msg.sender].x057 = x006.x008; // simply finish the x026
						return;
					} else {
						x053 = x001 - x051;
					}
				} else {
					x053 = x001 - x052;
				}

				if (x037 > x001) {
					if (x036 > x001) {
						// PLAYER WON
						if (!msg.sender.send(x026.x016 * 2)) throw; // send prize to the x049
						x028[msg.sender].x057 = x006.x011;
						return;
					} else {
						x038 = x001 - x036;
					}
				} else {
					x038 = x001 - x037;
				}

                // ?????????????????????? почему игра заканчивается?
				if (x038 == x053) {
					// TIE
					if (!msg.sender.send(x026.x016)) throw; // return x016 to the x049
					x028[msg.sender].x057 = x006.x012;
				} else if (x038 > x053) {
					// PLAYER WON
					if (!msg.sender.send(x026.x016 * 2)) throw; // send prize to the x049
					x028[msg.sender].x057 = x006.x011;
				} else {
					x028[msg.sender].x057 = x006.x008;
				}
			}
		}
	}

	function x018(uint8[] x021) private constant returns (uint8, uint8) {
		uint8 x054 = 0;
		uint8 x055 = 0; // in case of Ace there could be 2 different scores
		bool x017 = false;
		for (uint x039 = 0; x039 < x021.length; ++x039) {
			uint8 x019 = x021[x039];
			if (x004.x041(x019) && !x017) { // doesn't make sense to use the second Ace as 11, because it leads to the losing
				x055 += x004.x058(x019, true);
				x017 = true;
			} else {
				x055 += x004.x058(x019, false);
			}
			x054 += x004.x058(x019, false);
		}
		return (x054, x055);
	}

	function x032(uint8 x040) public x027 constant returns(uint8) {
		if (x040 < 0 || x040 > x028[msg.sender].x050.length) {
			throw;
		}
		return x028[msg.sender].x050[x040];
	}

	function x030(uint8 x040) public x027 constant returns(uint8) {
		if (x040 < 0 || x040 > x028[msg.sender].x035.length) {
			throw;
		}
		return x028[msg.sender].x035[x040];
	}

	function x033() public x027 constant returns(uint) {
		return x028[msg.sender].x050.length;
	}

	function x031() public x027 constant returns(uint) {
		return x028[msg.sender].x035.length;
	}

	function x029() public constant returns (uint8) {
		if (x028[msg.sender].x049 == 0) {
			throw; // x026 doesn't exist
		}

		x005 x026 = x028[msg.sender];

		if (x026.x057 == x006.x011) {
			return 1;
		}
		if (x026.x057 == x006.x008) {
			return 2;
		}
		if (x026.x057 == x006.x012) {
			return 3;
		}

		return 0; // the x026 is still going on
	}

}
