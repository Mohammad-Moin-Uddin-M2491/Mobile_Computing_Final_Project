//
//  IncomesListView.swift
//  Expense Tracker
//
//  
//

import SwiftUI

struct IncomesListView: View {
    @StateObject private var expenseVM = ExpenseHomeViewModel()
    @EnvironmentObject private var authVM: AuthViewModel

    private func sortedIncomes(_ incomes: [Income]) -> [Income] {
        incomes.sorted {
            switch ($0.date, $1.date) {
            case let (d0?, d1?):
                return d0 > d1
            case (nil, _?):
                return false
            case (_?, nil):
                return true
            case (nil, nil):
                return false
            }
        }
    }

    var body: some View {
        let currencySymbol = Currency.symbol(from: authVM.userProfile?.currency ?? "BDT - BD Taka")

        ScrollView {
            LazyVStack(spacing: 14) {
                if let incomes = expenseVM.allIncomeRecords, !incomes.isEmpty {
                    // Use enumerated index as unique identity
                    ForEach(Array(sortedIncomes(incomes).enumerated()), id: \.offset) { _, income in
                        IncomeRowView(
                            amountText: formatCurrency(income.amount, symbol: currencySymbol),
                            note: income.note,
                            dateText: formattedDate(income.date)
                        )
                    }
                } else {
                    VStack(spacing: 8) {
                        Image(systemName: "wallet.pass")
                            .font(.title3)
                            .foregroundColor(.white.opacity(0.7))
                        Text("No income records found")
                            .foregroundColor(.white)
                            .font(.headline)
                        Text("Add income entries to unlock trend insights.")
                            .foregroundColor(.white.opacity(0.65))
                            .font(.caption)
                    }
                    .padding(.top, 40)
                }
            }
            .padding()
        }
        .background(
            LinearGradient(
                colors: [Color.black, Color(red: 0.05, green: 0.07, blue: 0.11)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        )
        .navigationTitle("Income")
        .onAppear {
            Task { await expenseVM.getAllIncomeRecords() }
        }
    }
}

#Preview {
    NavigationStack {
        IncomesListView()
            .environmentObject(AuthViewModel())
            .preferredColorScheme(.dark)
    }
}
