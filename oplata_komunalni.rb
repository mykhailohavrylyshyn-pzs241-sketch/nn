# oplata_komunalni_fixed.rb
# Запуск: ruby oplata_komunalni_fixed.rb

# Використовуємо тільки базові можливості, прибираємо STDIN.gets (був проблемним в деяких терміналах)

require 'date'

# ────────────────────────────────────────────────
# Дані
# ────────────────────────────────────────────────

ACCOUNTS = {
  "12345678" => {
    name: "Михайло Іванович",
    address: "вул. Незалежності, 17, кв. 42, Калуш",
    services: {
      "Вода"        => { tariff: 38.50,  used: 12.3,  to_pay: 0.0 },
      "Електрика"   => { tariff: 4.32,   used: 245.0, to_pay: 0.0 },
      "Опалення"    => { tariff: 1850.0, used: 1.45,  to_pay: 0.0 },
      "Вивіз сміття"=> { tariff: 65.80,  used: 1.0,   to_pay: 0.0 }
    },
    total_due: 0.0,
    paid: false
  }
}

# ────────────────────────────────────────────────
# Функції
# ────────────────────────────────────────────────

def calculate_payments(account)
  total = 0.0
  account[:services].each do |service, data|
    amount = (data[:used] * data[:tariff]).round(2)
    data[:to_pay] = amount
    total += amount
  end
  account[:total_due] = total.round(2)
end

def show_account_info(account_number)
  account = ACCOUNTS[account_number]
  return nil unless account

  calculate_payments(account)

  puts "\n" + "═" * 60
  puts " ОСОБОВИЙ РАХУНОК: #{account_number}"
  puts " Власник:        #{account[:name]}"
  puts " Адреса:         #{account[:address]}"
  puts " Період:         лютий 2026"
  puts "═" * 60

  puts " Послуга           | Тариф     | Спожито   | До сплати"
  puts "═══════════════════╪═══════════╪═══════════╪═══════════"

  account[:services].each do |service, data|
    printf " %-17s │ %9.2f │ %9.1f │ %9.2f грн\n",
           service, data[:tariff], data[:used], data[:to_pay]
  end

  puts "═══════════════════════════════════════════════════════════════"
  printf " РАЗОМ ДО СПЛАТИ:                   %10.2f грн\n", account[:total_due]
  puts "═" * 60

  account
end

def pay(account)
  return if account[:paid]

  puts "\nСума до сплати: #{account[:total_due]} грн"
  print "Введіть суму (Enter = сплатити все): "
  input = gets.chomp.strip
  amount = input.empty? ? account[:total_due] : input.to_f

  if amount <= 0 || amount > account[:total_due] + 0.01
    puts "→ Некоректна сума!"
    return
  end

  puts "\nПідтвердження: сплачуємо #{amount.round(2)} грн"
  print "Введіть код підтвердження (тест: 1234): "
  code = gets.chomp.strip

  if code == "1234"
    account[:paid] = true
    account[:total_due] = (account[:total_due] - amount).round(2)
    puts "\n✅ ОПЛАТА УСПІШНА!"
    puts "Залишок: #{account[:total_due] > 0 ? account[:total_due] : '0.00'} грн"
  else
    puts "❌ Неправильний код — оплата скасована"
  end
end

# ────────────────────────────────────────────────
# Головний цикл
# ────────────────────────────────────────────────

system('clear') || system('cls') rescue nil

puts "СИСТЕМА ОПЛАТИ КОМУНАЛЬНИХ ПОСЛУГ (демо)"
puts "═══════════════════════════════════════\n"

loop do
  print "\nНомер рахунку (або 'вихід'): "
  number = gets.chomp.strip

  break if number.downcase == "вихід" || number.empty?

  account = show_account_info(number)

  if account.nil?
    puts "→ Такий рахунок не знайдено"
    next
  end

  if account[:total_due] <= 0
    puts "Наразі немає боргу ✓"
  else
    print "\nОплатити зараз? (так/ні): "
    answer = gets.chomp.strip.downcase
    pay(account) if answer.start_with?("т", "y", "так")
  end

  print "\nEnter → продовжити, 'вихід' → завершити: "
  break if gets.chomp.strip.downcase == "вихід"
end

puts "\nДякую за використання! Гарного дня в Калуші ✧"