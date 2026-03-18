<p align="center">
  <img src="public/folks-token.webp" alt="FOLKS Token" width="120" />
</p>

<h1 align="center">FOLKS Dashboard</h1>

<p align="center">
  On-chain analytics dashboard for the <strong>FOLKS Finance</strong> token — tracking supply, market cap, holders, and transfer activity across EVM chains.
</p>

---

## Overview

**FOLKS Dashboard** is a collection of SQL queries designed to power an analytics dashboard for the [FOLKS Finance](https://folks.finance) protocol token (`0xff7f8f301f7a706e3cfd3d2275f5dc0b9ee8009b`). The queries are built on top of an on-chain data warehouse (Dune-style SQL) and pull live price data from the [Vestige Labs API](https://api.vestigelabs.org) and supply data from the [Folks Finance API](https://api.folks.finance/supply).

---

## Queries

All queries live in the [`queries/`](./queries) directory.

| File | Description |
|---|---|
| [`stats.sql`](./queries/stats.sql) | High-level token stats: total transfers, unique senders, and USD volume since launch |
| [`tokenomics.sql`](./queries/tokenomics.sql) | Current price, circulating supply, and market cap snapshot |
| [`mcap.sql`](./queries/mcap.sql) | Daily market cap time series derived from on-chain mint/burn events and live price |
| [`circulating_supply.sql`](./queries/circulating_supply.sql) | Historical circulating supply over time |
| [`holders.sql`](./queries/holders.sql) | Current token holder distribution |
| [`holders_total.sql`](./queries/holders_total.sql) | Total cumulative holder count over time |
| [`daily_transfers.sql`](./queries/daily_transfers.sql) | Daily transfer volume (count and amount) |
| [`usd_transfers.sql`](./queries/usd_transfers.sql) | Daily transfer volume denominated in USD |
| [`active_addresses.sql`](./queries/active_addresses.sql) | Daily active unique addresses |
| [`ntt_algorand.sql`](./queries/ntt_algorand.sql) | NTT bridge activity from Algorand |
| [`total_supply.sql`](./queries/total_supply.sql) | Total token supply breakdown |

---

## Data Sources

| Source | Usage |
|---|---|
| `tokens.transfers` | On-chain ERC-20 transfer events |
| `tokens.erc20` | Token metadata (decimals, contract address) |
| [Vestige Labs API](https://api.vestigelabs.org) | Daily OHLCV price candles for FOLKS token |
| [Folks Finance API](https://api.folks.finance/supply) | Live circulating supply |

> **Token contract:** `0xff7f8f301f7a706e3cfd3d2275f5dc0b9ee8009b`  
> **Data start date:** `2025-09-08` (FOLKS token launch)

---

## Getting Started

These queries are intended to run inside a SQL analytics environment that supports:

- Standard ANSI SQL with window functions (`SUM ... OVER`, `PARTITION BY`)
- `http_get()` for live API calls
- `json_extract_scalar()` and `json_parse()` for JSON parsing
- `UNNEST()` for expanding JSON arrays

Compatible environments include [Dune Analytics](https://dune.com) and similar on-chain data platforms.

---

## License

MIT