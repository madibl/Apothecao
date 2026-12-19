extends RefCounted
class_name QiState

## A customer's Qi. Balance bars run -100..100 with 0 = balanced.
## Urgency / persistence run 0..100 and decide which medicine form fits best.

enum Form { LIQUID, POWDER, PILLS }

const BALANCE_KEYS: Array[StringName] = [&"qi_quantity", &"thermal_balance", &"qi_circulation"]
const SYMPTOM_THRESHOLD := 15

var qi_quantity: int = 0       # deficit (-) .. abundance (+)
var thermal_balance: int = 0   # cold (-) .. hot (+)
var qi_circulation: int = 0    # stagnant (-) .. flowing (+)
var urgency: int = 0           # 0..100, how fast it needs to act
var persistence: int = 0       # 0..100, how long it needs to last

# The form whose speed/duration best matches urgency and persistence.
var ideal_form: Form = Form.POWDER


## Creates an affliction that is always treatable with at most 3 catalog herbs:
## it is the inverse of a random 1-3 herb remedy, with some variation.
static func random_affliction() -> QiState:
	var s := QiState.new()
	var herbs := HerbCatalog.all()

	var totals := Vector3.ZERO
	for attempt in 20:
		totals = Vector3.ZERO
		for i in randi_range(1, 3):
			var h: HerbData = herbs.pick_random()
			totals += Vector3(h.qi_quantity, h.thermal_balance, h.qi_circulation)
		# Re-roll remedies whose herbs mostly cancel out (boring customer).
		if absf(totals.x) + absf(totals.y) + absf(totals.z) >= 25:
			break

	var strength := randf_range(0.8, 1.2)
	# No herb lowers quantity or circulation, so those bars never go positive.
	s.qi_quantity = clampi(roundi(-totals.x * strength + randf_range(-5, 5)), -100, 0)
	s.thermal_balance = clampi(roundi(-totals.y * strength + randf_range(-5, 5)), -100, 100)
	s.qi_circulation = clampi(roundi(-totals.z * strength + randf_range(-5, 5)), -100, 0)

	match randi() % 3:
		0: # Acute: comes on fast, passes quickly -> liquid (decoction)
			s.urgency = randi_range(65, 100)
			s.persistence = randi_range(0, 35)
			s.ideal_form = Form.LIQUID
		1: # Chronic: slow, long-lasting -> pills
			s.urgency = randi_range(0, 35)
			s.persistence = randi_range(65, 100)
			s.ideal_form = Form.PILLS
		_: # In between -> powder
			s.urgency = randi_range(35, 65)
			s.persistence = randi_range(35, 65)
			s.ideal_form = Form.POWDER

	return s


## What the customer says about how they feel.
func describe() -> String:
	var lines: Array[String] = []

	if thermal_balance <= -SYMPTOM_THRESHOLD:
		lines.append(["I can't stop shivering, even by the fire.",
			"My hands and feet are always cold."].pick_random())
	elif thermal_balance >= SYMPTOM_THRESHOLD:
		lines.append(["I feel feverish, and I'm always thirsty.",
			"I feel hot and restless all the time."].pick_random())

	if qi_quantity <= -SYMPTOM_THRESHOLD:
		lines.append(["I'm exhausted, no matter how much I sleep.",
			"I have no energy at all lately."].pick_random())

	if qi_circulation <= -SYMPTOM_THRESHOLD:
		lines.append(["Everything feels tight and stuck, like my chest is in a knot.",
			"I feel bloated and tense."].pick_random())

	if lines.is_empty():
		lines.append("I just feel a little off.")

	match ideal_form:
		Form.LIQUID:
			lines.append("It came on suddenly. Please, I need relief fast!")
		Form.PILLS:
			lines.append("It's been dragging on for months now.")
		Form.POWDER:
			lines.append("It's been bothering me for a few weeks.")

	return "“Doctor... " + " ".join(lines) + "”"
