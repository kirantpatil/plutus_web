# frozen_string_literal: true

PlutusWeb::Engine.routes.draw do
  root to: "reports#balance_sheet"

  # Accounts — ledger view
  resources :accounts, only: %i[index show] do
    collection do
      get :assets
      get :liabilities
      get :equity
      get :revenue
      get :expenses
    end
  end

  # Entries — journal
  resources :entries, only: %i[index show]

  # Reports
  namespace :reports do
    get :balance_sheet,   as: :balance_sheet
    get :income_statement, as: :income_statement
    get :trial_balance,   as: :trial_balance

    # PlutusTally extended reports (only available if plutus_tally is loaded)
    get :gstr1,           as: :gstr1
    get :bank_reconciliation, as: :bank_reconciliation
    get :ageing_debtors,  as: :ageing_debtors
    get :ageing_creditors, as: :ageing_creditors
    get :cost_centre,     as: :cost_centre
    get :tds_payable,     as: :tds_payable
  end
end
