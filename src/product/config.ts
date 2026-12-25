import { AnkaraPass4ed1Abi, AnkaraPass4ed1Address } from "../contracts";
import { chain } from "../lib/chain";
import { toHex } from "viem";
import type { Action, Field, Snapshot } from "./types";
import { amount, integer, text, walletAddress } from "./types";

export const address = AnkaraPass4ed1Address[chain.id];
export const abi = AnkaraPass4ed1Abi;
export const display = {
  "note": "One ticket per wallet. Show your ticket number and wallet at the door. The publisher checks the holder before marking a ticket used.",
  "empty": "Your ticket number appears here after purchase. Connect the wallet that bought it.",
  "ledger": "Your ticket stub",
  "actionTitle": "Ticket counter",
  "metricLabels": [
    "Seats left",
    "Checked in",
    "Ticket price"
  ],
  "units": [
    "count",
    "count",
    "gd"
  ],
  "states": [
    "Ready at the door",
    "Checked in"
  ],
  "mark": "▣"
};
export function actions(data: Snapshot, account: string): Action[] {
  const result: Action[] = [];
  if (data.metrics[0] && !data.rows.length) result.push({ button: "Buy ticket", done: "Ticket purchased", method: "mint", spend: () => data.metrics[2] });
  if (data.metrics[3]) {
    result.push({ button: "Check in ticket", done: "Guest checked in", method: "checkIn",
      fields: [{ key: "id", label: "Ticket number", kind: "integer" }, { key: "person", label: "Holder wallet", kind: "address" }],
      args: (v) => [integer(v.id), walletAddress(v.person)] });
    result.push({ button: "Collect ticket sales", done: "Ticket sales collected", method: "withdraw", args: () => [account] });
  }
  return result;
}
