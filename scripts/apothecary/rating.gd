extends RefCounted
class_name Rating

## Scores a delivered remedy.
##
## Balance (most of the score): how much of the customer's Qi imbalance was
## removed. 1.0 = perfectly balanced, 0 = no better (or worse) than before.
## Form fit: whether the form's speed/duration suits the customer's
## urgency/persistence (see QiState.ideal_form).

const BALANCE_WEIGHT := 0.75
const FORM_WEIGHT := 0.25

# Minimum total score for each grade, best first.
const GRADES := [["S", 0.92], ["A", 0.82], ["B", 0.70], ["C", 0.55], ["D", 0.40], ["F", 0.0]]

const GRADE_COLORS := {
	"S": Color(1.0, 0.85, 0.25), "A": Color(0.45, 0.9, 0.45), "B": Color(0.4, 0.8, 0.85),
	"C": Color(0.95, 0.9, 0.45), "D": Color(1.0, 0.6, 0.3), "F": Color(1.0, 0.3, 0.3),
}

const REACTIONS := {
	"S": "I feel completely renewed! You're a true master.",
	"A": "That's so much better. Thank you, doctor!",
	"B": "I'm feeling better. Thank you.",
	"C": "It helped a little, I suppose.",
	"D": "I don't feel much different...",
	"F": "Ugh... I think I feel worse.",
}

var before := {}           # key -> customer's Qi before
var after := {}            # key -> customer's Qi after the remedy
var balance_score := 0.0   # 0..1
var form_score := 0.0      # 0..1
var score := 0.0           # 0..1
var grade := "F"
var chosen_form: int = -1
var ideal_form: int = -1


static func evaluate(qi: QiState, remedy: Remedy) -> Rating:
	var r := Rating.new()
	r.after = remedy.result_for(qi)
	r.chosen_form = remedy.form
	r.ideal_form = qi.ideal_form

	var imbalance_before := 0.0
	var imbalance_after := 0.0
	for key in QiState.BALANCE_KEYS:
		r.before[key] = qi.get(key)
		imbalance_before += absf(r.before[key])
		imbalance_after += absf(r.after[key])

	if imbalance_before <= 0.0:
		r.balance_score = 1.0 if imbalance_after <= 0.0 else 0.0
	else:
		r.balance_score = clampf(1.0 - imbalance_after / imbalance_before, 0.0, 1.0)

	# Forms run fastest -> slowest (LIQUID, POWDER, PILLS): one step off is half credit.
	var form_distance := absi(r.chosen_form - r.ideal_form)
	r.form_score = [1.0, 0.5, 0.0][mini(form_distance, 2)]

	r.score = BALANCE_WEIGHT * r.balance_score + FORM_WEIGHT * r.form_score
	for entry in GRADES:
		if r.score >= entry[1]:
			r.grade = entry[0]
			break
	return r


## What the customer says after taking the remedy.
func reaction() -> String:
	var text: String = REACTIONS[grade]
	if chosen_form > ideal_form:
		text += " But it took so long to start working."
	elif chosen_form < ideal_form:
		text += " But it wore off so quickly."
	return "“" + text + "”"


func form_fit_text() -> String:
	return ["a good fit", "an okay fit", "a poor fit"][mini(absi(chosen_form - ideal_form), 2)]
