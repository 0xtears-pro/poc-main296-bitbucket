# LandLayer property contract prototype

These Solidity sources are an initial prototype for property share offerings. They are not deployed or connected to the React application.

## Contracts

- `PropertyInvestmentManager.sol` creates offerings, accepts exact ETH payments for whole shares, holds the investment principal, and forwards rental income to the corresponding share token.
- `PropertyShareToken.sol` is an ERC20-style token for one offering. Investors can transfer shares and claim their accrued ETH distributions.

Each offering uses 18 token decimals. `pricePerShareWei` is the ETH price for one whole share; `maxShares` is a whole-share count. `propertyReference` should be an opaque identifier or content reference, not sensitive personal information.

## Lifecycle

1. The manager owner calls `createOffering` with the property reference, token metadata, treasury, share price, and share cap.
2. Investors call `buyShares` with the share count and exact ETH amount.
3. After the offering is closed or fully funded, the owner calls `withdrawFunding` to send that offering's unwithdrawn principal to its treasury.
4. An authorized rental-income payer calls `distributeRent` with ETH. Token holders call `claimDividend` to pull their accrued share.

The contract currently allows anyone to submit rental distributions. Owner permissions are centralized, and the token is not ERC20Permit or ERC777 compatible. Before real use, the design needs independent security review, legal and compliance review, carefully defined operating roles, and production deployment/configuration. Token balances represent on-chain accounting only; they do not establish legal title to property or guarantee returns.
