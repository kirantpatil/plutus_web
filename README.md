# plutus-web

> A mountable Rails engine that provides a complete web UI for the [Plutus](https://github.com/mbulat/plutus) double-entry accounting gem — extracted, extended, and redesigned.

---

## What This Does

Plutus ships with basic, un-styled views baked into the gem itself. `plutus-web` moves those views into a dedicated engine so you can:

- Mount it independently with its own layout and auth
- Get a dark-themed, mobile-friendly UI out of the box
- Access Tally-style reports when `plutus_tally` is also loaded
- Customise or override any view in your app without forking Plutus

---

## Installation

```ruby
# Gemfile
gem 'plutus'
gem 'plutus-web'

# Optional: Tally-extended reports
gem 'plutus_tally'
```

```bash
bundle install
rails generate plutus_web:install
```

Then mount in `config/routes.rb`:

```ruby
mount PlutusWeb::Engine => "/accounts", as: "plutus_web"
```

---

## Configuration

Edit `config/initializers/plutus_web.rb`:

```ruby
PlutusWeb.configure do |config|
  # Authentication (nil = open access)
  config.authenticate = ->(controller) { controller.current_user&.admin? }

  config.entries_per_page  = 25
  config.currency_symbol   = "₹"
  config.currency_unit     = "INR"
  config.app_name          = "B·Spice Accounts"

  # Auto-detected; override if needed
  config.plutus_tally_enabled = defined?(PlutusTally)
end
```

---

## Pages & Routes

| URL | Description |
|---|---|
| `/accounts` | Balance Sheet (home) |
| `/accounts/reports/income_statement` | Profit & Loss |
| `/accounts/reports/trial_balance` | Trial Balance |
| `/accounts/accounts` | Chart of Accounts |
| `/accounts/accounts/:id` | Ledger for one account |
| `/accounts/entries` | Journal (filterable by date, type, search) |
| `/accounts/entries/:id` | Voucher detail |
| `/accounts/reports/gstr1` | GSTR-1 outward supplies *(PlutusTally)* |
| `/accounts/reports/bank_reconciliation` | BRS *(PlutusTally)* |
| `/accounts/reports/ageing_debtors` | Debtors ageing *(PlutusTally)* |
| `/accounts/reports/ageing_creditors` | Creditors ageing *(PlutusTally)* |
| `/accounts/reports/cost_centre` | Cost centre P&L *(PlutusTally)* |
| `/accounts/reports/tds_payable` | TDS payable summary *(PlutusTally)* |

---

## Overriding Views

Any view can be overridden in your app:

```
app/views/plutus_web/reports/balance_sheet.html.erb  ← overrides gem's version
```

---

## Authentication Examples

```ruby
# Devise
config.authenticate = ->(c) { c.current_user&.admin? }

# HTTP Basic
config.authenticate = ->(c) {
  c.authenticate_or_request_with_http_basic("Accounts") { |u, p|
    u == "admin" && p == ENV["PLUTUS_PASSWORD"]
  }
}

# Pundit
config.authenticate = ->(c) { c.policy(:accounts).view? }
```

---

## Relationship to plutus and plutus_tally

```
plutus          ← double-entry engine (models, migrations)
plutus_tally    ← Tally-compatible extensions (GST, TDS, groups, inventory)
plutus-web      ← web UI layer (controllers, views, routes, assets)
```

All three are independent. `plutus-web` works with just `plutus`. Adding `plutus_tally` unlocks the extended report pages automatically.

---

## License

MIT — B T Patil OPC Private Limited
