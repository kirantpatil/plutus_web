# frozen_string_literal: true

module PlutusWeb
  class ReportsController < ApplicationController

    # ── Balance Sheet ────────────────────────────────────────────────────────
    def balance_sheet
      @assets      = Plutus::Asset.order(:name)
      @liabilities = Plutus::Liability.order(:name)
      @equity      = Plutus::Equity.order(:name)

      opts = { to_date: @to_date.to_s }
      @total_assets      = @assets.sum      { |a| a.balance(**opts) }
      @total_liabilities = @liabilities.sum { |a| a.balance(**opts) }
      @total_equity      = @equity.sum      { |a| a.balance(**opts) }

      # Retained earnings = Revenue - Expenses for the period
      @retained_earnings = Plutus::Revenue.all.sum { |a| a.balance(**opts) } -
                           Plutus::Expense.all.sum  { |a| a.balance(**opts) }

      @total_equity_and_liabilities = @total_liabilities + @total_equity + @retained_earnings
    end

    # ── Income Statement / P&L ───────────────────────────────────────────────
    def income_statement
      opts = { from_date: @from_date.to_s, to_date: @to_date.to_s }

      @revenues = Plutus::Revenue.order(:name).map do |a|
        { account: a, balance: a.balance(**opts) }
      end
      @expenses = Plutus::Expense.order(:name).map do |a|
        { account: a, balance: a.balance(**opts) }
      end

      @total_revenue  = @revenues.sum { |r| r[:balance] }
      @total_expenses = @expenses.sum { |r| r[:balance] }
      @net_profit     = @total_revenue - @total_expenses
    end

    # ── Trial Balance ────────────────────────────────────────────────────────
    def trial_balance
      opts = { from_date: @from_date.to_s, to_date: @to_date.to_s }

      @rows = Plutus::Account.order(:type, :name).map do |acct|
        bal = acct.balance(**opts)
        {
          account: acct,
          type:    acct.type.sub("Plutus::", ""),
          debit:   bal.positive? ? bal : 0,
          credit:  bal.negative? ? bal.abs : 0,
        }
      end

      @total_debit  = @rows.sum { |r| r[:debit] }
      @total_credit = @rows.sum { |r| r[:credit] }
    end

    # ── GSTR-1 (requires PlutusTally) ───────────────────────────────────────
    def gstr1
      require_plutus_tally!
      @report = PlutusTally::Reports.gstr1_summary(from_date: @from_date, to_date: @to_date)
    end

    # ── Bank Reconciliation ──────────────────────────────────────────────────
    def bank_reconciliation
      require_plutus_tally!
      @bank_accounts = Plutus::Account.bank_accounts.order(:name)
      @selected_bank = params[:bank_account]
      if @selected_bank.present?
        @report = PlutusTally::Reports.bank_reconciliation(
          bank_account_name: @selected_bank,
          as_of: @to_date
        )
      end
    end

    # ── Debtors Ageing ───────────────────────────────────────────────────────
    def ageing_debtors
      require_plutus_tally!
      @rows = PlutusTally::Reports.debtors_outstanding(as_of: @to_date)
      @total_outstanding = @rows.sum { |r| r[:balance] }
    end

    # ── Creditors Ageing ─────────────────────────────────────────────────────
    def ageing_creditors
      require_plutus_tally!
      @rows = PlutusTally::Reports.creditors_outstanding(as_of: @to_date)
      @total_outstanding = @rows.sum { |r| r[:balance] }
    end

    # ── Cost Centre P&L ──────────────────────────────────────────────────────
    def cost_centre
      require_plutus_tally!
      @cost_centres = PlutusTally::CostCentre.order(:category, :name)
      @selected_cc  = params[:cost_centre]
      if @selected_cc.present?
        @report = PlutusTally::Reports.cost_centre_pl(
          cost_centre_name: @selected_cc,
          from_date: @from_date,
          to_date:   @to_date
        )
      end
    end

    # ── TDS Payable ──────────────────────────────────────────────────────────
    def tds_payable
      require_plutus_tally!
      @rows = PlutusTally::Reports.tds_payable_summary(from_date: @from_date, to_date: @to_date)
      @total_tds = @rows.sum { |r| r[:amount_payable] }
    end

    private

    def require_plutus_tally!
      unless PlutusWeb.configuration.plutus_tally_enabled
        render plain: "PlutusTally gem is not loaded. Add gem 'plutus_tally' to your Gemfile.",
               status: :not_implemented
      end
    end
  end
end
