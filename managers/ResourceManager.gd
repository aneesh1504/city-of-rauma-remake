extends Node
class_name ResourceManager

## ResourceManager - Tracks all game resources
## Money, Population, Happiness/Approval

# Starting values (based on screenshots showing 1320-1500 starting money)
const STARTING_MONEY: int = 1500
const STARTING_HAPPINESS: float = 50.0  # Percentage (screenshots show ~50%)

# Current resources
var money: int = STARTING_MONEY
var population: int = 0
var happiness: float = STARTING_HAPPINESS  # 0-100 percentage

# Economic modifiers
var has_paper_mill: bool = false
const PAPER_MILL_TAX_MULTIPLIER: float = 1.5
const BASE_TAX_PER_RESIDENT: int = 1  # Tax per resident per day

# Tree economy
const TREE_BULLDOZE_COST: int = 5  # Cost to remove tree normally
const TREE_BULLDOZE_REWARD: int = 3  # Money gained when Paper Mill exists

# Signals
signal money_changed(new_amount: int, change: int)
signal population_changed(new_amount: int, change: int)
signal happiness_changed(new_amount: float)
signal paper_mill_status_changed(has_mill: bool)
signal insufficient_funds(required: int, available: int)

func _ready() -> void:
	print("ResourceManager: Initialized with $%d" % money)

## Add money (positive change)
func add_money(amount: int) -> void:
	var old_money: int = money
	money += amount
	money_changed.emit(money, amount)
	print("ResourceManager: +$%d (Total: $%d)" % [amount, money])

## Spend money (returns true if successful, false if insufficient)
func spend_money(amount: int) -> bool:
	if money >= amount:
		var old_money: int = money
		money -= amount
		money_changed.emit(money, -amount)
		print("ResourceManager: -$%d (Total: $%d)" % [amount, money])
		return true
	else:
		insufficient_funds.emit(amount, money)
		print("ResourceManager: Insufficient funds! Need $%d, have $%d" % [amount, money])
		return false

## Check if can afford
func can_afford(amount: int) -> bool:
	return money >= amount

## Add population
func add_population(amount: int) -> void:
	var old_pop: int = population
	population += amount
	population_changed.emit(population, amount)
	print("ResourceManager: +%d residents (Total: %d)" % [amount, population])

## Remove population
func remove_population(amount: int) -> void:
	var old_pop: int = population
	population = max(0, population - amount)
	var actual_change: int = old_pop - population
	population_changed.emit(population, -actual_change)

## Set happiness directly
func set_happiness(value: float) -> void:
	happiness = clamp(value, 0.0, 100.0)
	happiness_changed.emit(happiness)

## Modify happiness
func modify_happiness(delta: float) -> void:
	set_happiness(happiness + delta)

## Register Paper Mill (called when Paper Mill is built)
func register_paper_mill() -> void:
	if not has_paper_mill:
		has_paper_mill = true
		paper_mill_status_changed.emit(true)
		print("ResourceManager: Paper Mill registered! Tax multiplier active (1.5x)")

## Unregister Paper Mill (called when Paper Mill is destroyed)
func unregister_paper_mill() -> void:
	if has_paper_mill:
		has_paper_mill = false
		paper_mill_status_changed.emit(false)
		print("ResourceManager: Paper Mill removed. Tax multiplier inactive.")

## Calculate daily tax income
func calculate_daily_tax() -> int:
	var base_tax: int = population * BASE_TAX_PER_RESIDENT
	if has_paper_mill:
		return int(base_tax * PAPER_MILL_TAX_MULTIPLIER)
	return base_tax

## Process daily tick (called by GameManager)
func process_daily_tick() -> void:
	# Collect taxes
	var tax_income: int = calculate_daily_tax()
	if tax_income > 0:
		add_money(tax_income)
		print("ResourceManager: Collected $%d in taxes" % tax_income)

## Get cost for bulldozing a tree
func get_tree_bulldoze_cost() -> int:
	if has_paper_mill:
		return -TREE_BULLDOZE_REWARD  # Negative cost = reward
	return TREE_BULLDOZE_COST

## Process tree bulldoze (returns true if successful)
func process_tree_bulldoze() -> bool:
	if has_paper_mill:
		# Paper Mill exists: GAIN money for logging
		add_money(TREE_BULLDOZE_REWARD)
		return true
	else:
		# No Paper Mill: SPEND money to clear
		return spend_money(TREE_BULLDOZE_COST)

## Get formatted money string
func get_money_string() -> String:
	return "$%d" % money

## Get formatted population string
func get_population_string() -> String:
	return "%d" % population

## Get formatted happiness string
func get_happiness_string() -> String:
	return "%d%%" % int(happiness)

## Get happiness as thumbs up/down ratio (for UI)
func get_happiness_icon() -> String:
	if happiness >= 60:
		return "thumbs_up"
	elif happiness <= 40:
		return "thumbs_down"
	else:
		return "neutral"

## Reset to starting values (for new game)
func reset() -> void:
	money = STARTING_MONEY
	population = 0
	happiness = STARTING_HAPPINESS
	has_paper_mill = false
	
	money_changed.emit(money, 0)
	population_changed.emit(population, 0)
	happiness_changed.emit(happiness)
	paper_mill_status_changed.emit(false)

