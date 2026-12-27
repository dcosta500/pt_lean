import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Lei n.º 64-B/2011 (Orçamento do Estado para 2012), batch 003

## Articles formalized
Art. 151 (transitional LGT rules: electronic mailbox deadlines, immediate application, interest only after entry into
force); art. 155 (the RGIT articles 22, 23, 26, 29, 31, 87, 89, 95, 96, 97, 97-A, 104, 108 to 129 as reworded: coima
frames, the simple/grave split, the corporate ceilings, the payment reductions, the prison and day-fine frames and
the value thresholds of the crimes); art. 162 (RFAI 2009 until 31 December 2012); art. 164 (SIFIDE II transitional
rule); art. 166 (RERT III: rate, valuation, deadlines, effects, 60 % surcharge); art. 172 (the 5 % IVA deduction
ceiling of the legislative authorization); art. 173 (Schuldscheindarlehen interest exemption); art. 179 (IPSS and
Santa Casa IVA refund in 2012); art. 193 (coima for using health services without paying the taxa moderadora);
art. 197 (60 days for the municipal deliberation); art. 199 and 200 (compulsory deposits: 30 days, 5-year prescription);
art. 202 (retired persons in public functions: option within 10 days, default suspension of the pension);
art. 206 (occupations older than five years); art. 208 (payments to suppliers); art. 211 (earmarking of IVA revenue
in 2012); art. 212 (5 % IRS share of the local authorities of the autonomous regions).
No article of the batch is triaged.

## Modelling choices and readings
* Money is `Cents` (1 EUR = 100). Percentages are `Rate` in milli-percent; a product `amount * rate` is in units of 10^-5
  cent (`scaled`). Nothing is rounded because the statute never says how.
* Art. 155 only reproduces the paragraphs that the amending law spells out; paragraphs shown as "..." are not in the
  text and are not modelled (for instance the conduct list of the RGIT art. 95 n.º 1 a) to d), or the maximum that
  art. 114 n.º 1 sets). Where a rule needs such a paragraph it is an input (for example `abstractMax` in `art114n2Frame`).
  Every "coima de X a Y" is a `Frame` (`lo`, `hi` in cents); the corporate-person ceilings of RGIT art. 26 n.º 1 are
  separate (`art26CorporateCeiling`).
* RGIT art. 23: "simples" if the maximum does not exceed 5750 EUR, "grave" if above or if the law expressly says so
  "independentemente da coima aplicável". Read literally, a coima with maximum <= 5750 EUR that the law expressly calls
  grave satisfies both texts (`art23_literal_overlap`); the word "independentemente" is read as making "grave" win.
* RGIT art. 29: the 12,5 % / 25 % reduction is a percentage of the legal minimum. The text of alínea c) is not given, so
  `art29Rate` returns `none` outside a) and b). Days are counted from the day of the infraction
  ("nos 30 dias posteriores"), so 30 days later is still in time, and an end on a Sunday or holiday
  passes to the next working day (Código Civil, art. 279 e)), `art29PromptLimit`.
* RGIT art. 95, 96: a crime only above the threshold ("superior a"); exactly 15 000 EUR is not a crime. "Não havendo lugar
  a prestação tributária" is `taxDue = none`. RGIT art. 108 n.º 1 / 109 n.º 1: coima for the facts that are not a crime
  by value, or negligent whatever the value.
* RGIT art. 104: n.º 2 "a mesma pena" refers to the penalty of n.º 1, which the amending text does not reproduce, so it is
  an input (`penalty1`). n.º 3 (advantage above 200 000 EUR) is read as a stand-alone qualification.
* RGIT art. 118: "entre 750 EUR e o triplo do imposto ..., até 37 500 EUR" is read as lower bound 750 EUR and upper bound
  `min (3 * tax, 37 500 EUR)`. For tax below 250 EUR this frame is empty (`art118_frame_empty_when_tax_small`); the text does
  not say what happens then.
* RGIT art. 114 n.º 2: the lower bound is 15 % and the upper bound half of the missing tax, never above the abstract maximum
  (an input, not in the text).
* Art. 166 (RERT III): the "majoração em 60 %" is the surcharge of 60 % of the tax due, so the total
  is 160 % of it. "Em simultâneo ou nos 10 dias posteriores" means payment from the declaration date
  to the 10th day after it. The 10 dias úteis of n.º 6 and 7 are counted from the delivery of the
  declaration and from the payment (Monday to Friday, without national holidays, `cpaEnd`).
* Art. 166, artigo 4 n.º 3: the knowledge and coverage conditions bind both the assessment
  procedure and the criminal or contra-ordenação one («em qualquer dos casos»). Another reading
  joins «em qualquer dos casos» to the criminal and contra-ordenação procedures only, so that an
  assessment procedure already begun defeats the effects even if not yet known to the taxpayer.
* Art. 193: the cap of RGCO art. 17 is not in the text and is an input (`rgcoCap`); negligence reduces that capped maximum by
  one third (checked as `3 * fine <= 2 * max`, exact).
* Art. 200: the five years end on the fifth anniversary of the notification (day clamped to the
  month length), passed from a Sunday or holiday to the next working day (Código Civil, arts. 279 e)
  and 296, `passaFim`); the right is prescribed from the day after. The other reading: a
  prescription is a duration, and its end does not pass. "Salvo norma especial" is a `Bool` input.
* Art. 202: an option communicated after the 10 days is read as no option (the text only speaks of "sem que tenha sido
  manifestada a opção" after that deadline).
* Art. 197 n.º 2: the decision of the câmara is taken in an administrative procedure, so the 60 days
  are working days (CPA of 1991, art. 72 n.º 1 b)).
* Other periods for an act (art. 166, RERT III artigo 5 n.º 3; art. 173 n.º 2; art. 193 n.os 5 and
  6; art. 199 n.º 2; art. 202 n.º 3; art. 208 n.º 7): an end on a Sunday or holiday passes to the
  next working day (DL 47344/1966 [anexo] art. 279 e)). A Saturday does not move: 30 June 2012 (art.
  166) and 31 March 2012 (art. 208 n.º 8) stay. The other fixed dates (arts. 151 and 164) are open
  days.
* `calendario` takes out four holidays from 2013 to 2015 (Lei 23/2012 art. 10 n.º 1). In 2012 it is
  the national calendar.
* Art. 193 n.º 6: the 60 days run from the last day to pay, after it passes to a working day.
* Art. 208 n.º 9: with funds, or access to them, a manager is liable for not paying or for not
  creating the conditions to pay. Another reading takes the two as alternative ways of meeting one
  duty, so that only who did neither is liable.
* Art. 211: the text does not say how a shortfall of revenue is split between a) and b); `art211Valid` only requires the
  caps and the total not to exceed the revenue.

## Findings
None. The RGIT text of the one finding this module had was replaced: see the first observation.

## Observations that are not findings
* `art29_late_payment_beats_prompt_payment_after_denuncia`: in the text of this law, RGIT art. 29
  n.º 1 a) lists "auto de notícia, recebida participação ou denúncia" but b) lists only "auto de
  notícia, recebida participação". Reading "participação" and "denúncia" as different things (as a)
  does), a taxpayer who asks to pay within 30 days after a denúncia gets no reduction, while one who
  waits beyond 30 days with the same denúncia gets the 25 % reduction. The other paragraphs of the
  article are not spelled out in the amending text. Withdrawn as a finding, historical note: Lei
  7/2021 art. 6 replaced RGIT arts. 29 and 30. The reduction is now in art. 30 n.º 1, whose only
  condition of this kind is a), «Sem que tenha sido levantado auto de notícia, recebida participação
  ou denúncia ou iniciado procedimento de inspeção tributária», with no period of 30 days after the
  denúncia and no reduction to 25 %.
* `rgit_minimum_below_general_floor`: three frames (RGIT art. 117 n.º 3, 119 n.º 4, 125 n.º 1) have a minimum of 35 EUR
  while art. 26 n.º 3 sets the minimum coima to pay at 50 EUR (25 EUR if reduced). Which one prevails is a matter of
  interpretation.
* `art23_literal_overlap`, `art118_frame_empty_when_tax_small`: see the readings above.

## Left out
The conduct descriptions of the elided alíneas, the text of the RGIT paragraphs shown as "...", the content of the acts
referred to (LGT, Código dos Impostos Especiais sobre o Consumo, SIFIDE II, Lei 2/2007, DL 20/90, DL 280/2007, Estatuto
da Aposentação), the form of the RERT III declaration (portaria), and the competences and publication duties that carry no
decidable condition (art. 172 n.º 2 a) to g), art. 173 apart from the exemption, art. 193 n.º 4 and 7, art. 208 n.º 3, 5, 6, 11
to 13).
-/

namespace Law.Acts.Lei_64_B_2011.P003

open Law
open Law.Prazos (calendario ccEnd cpaEnd passaFim)

/-- Whole euros as cents. -/
def eur (n : Nat) : Cents := (n : Int) * 100

/-- Date plus whole years; 29 February is clamped to the last day of the target month. -/
def addYears (t : Date) (k : Nat) : Date :=
  ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-- Date of entry into force of this law is an input throughout; the day of the end of a month: -/
def monthEnd (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

/-! ### Art. 151 -/

/-- Facts that place a taxpayer of LGT art. 19 n.º 9 in one of the two groups of art. 151 n.º 1. -/
structure MailboxTaxpayer where
  subjectToLgt19n9 : Bool
  isIrcTaxpayer : Bool
  ivaNormalRegime : Bool
  ivaMonthlyNormalRegime : Bool
  hasOrWouldNeedOrganizedAccounting : Bool

/-- Source: Lei 64-B/2011 [decreto] art. 151 n.º 1 a) (vigor 1900-01-01). Group a): IRC taxpayers, and taxpayers in the monthly normal IVA regime that have or must have organized accounting. -/
def MailboxTaxpayer.groupA (t : MailboxTaxpayer) : Bool :=
  t.isIrcTaxpayer || (t.ivaMonthlyNormalRegime && t.hasOrWouldNeedOrganizedAccounting)

/-- Source: Lei 64-B/2011 [decreto] art. 151 n.º 1 b) (vigor 1900-01-01). Group b): taxpayers in the normal IVA regime not covered by group a). -/
def MailboxTaxpayer.groupB (t : MailboxTaxpayer) : Bool := t.ivaNormalRegime && !t.groupA

/-- Source: Lei 64-B/2011 [decreto] art. 151 n.º 1 (vigor 1900-01-01). Deadline to create and communicate the electronic mailbox: 30 March 2012 for group a), 30 April 2012 for group b); none for others. -/
def art151MailboxDeadline (t : MailboxTaxpayer) : Option Date :=
  if !t.subjectToLgt19n9 then none
  else if t.groupA then some ⟨2012, 3, 30⟩
  else if t.groupB then some ⟨2012, 4, 30⟩
  else none

/-- Source: Lei 64-B/2011 [decreto] art. 151 n.º 1 (vigor 1900-01-01). The duty is met when the mailbox was created and communicated through the portal by the deadline of the taxpayer's group. -/
def art151MailboxComplied (t : MailboxTaxpayer) (communicatedOn : Date) : Bool :=
  match art151MailboxDeadline t with
  | some d => decide (communicatedOn ≤ d)
  | none => true

/-- Source: Lei 64-B/2011 [decreto] art. 151 n.º 2 (vigor 1900-01-01). The new wording of LGT art. 44 n.º 2 applies at once to every tax enforcement process pending at the date this law enters into force. -/
def art151NewLgt44n2Applies (executionPendingAtEntryIntoForce : Bool) : Bool := executionPendingAtEntryIntoForce

/-- Source: Lei 64-B/2011 [decreto] art. 151 n.º 3 (vigor 1900-01-01). The new wording of LGT art. 43 n.º 5 and art. 44 n.º 3 applies at once to final judicial decisions whose execution is pending at entry into force. -/
def art151NewLgt43n5Applies (finalDecision executionPendingAtEntryIntoForce : Bool) : Bool :=
  finalDecision && executionPendingAtEntryIntoForce

/-- Source: Lei 64-B/2011 [decreto] art. 151 n.º 4 (vigor 1900-01-01). Interest owed under the new wording (pending executions and pending decisions) applies only to the period from entry into force: the number of days of [start, end] after the entry into force. -/
def art151InterestDays (periodStart periodEnd entryIntoForce : Date) : Nat :=
  if periodStart.toDays < entryIntoForce.toDays then periodEnd.toDays - entryIntoForce.toDays
  else periodEnd.toDays - periodStart.toDays

/-- No interest accrues for a period that ended on or before the entry into force. -/
theorem art151_interest_zero_before_entry (s e f : Date) (h : e.toDays ≤ f.toDays) :
    art151InterestDays s e f = 0 := by
  unfold art151InterestDays
  split <;> omega

/-- A period that starts on or after the entry into force is counted whole. -/
theorem art151_interest_whole_after_entry (s e f : Date) (h : f.toDays ≤ s.toDays) :
    art151InterestDays s e f = e.toDays - s.toDays := by
  unfold art151InterestDays
  split <;> omega

/-! ### Art. 155: RGIT -/

/-- A coima frame: minimum and maximum in cents. -/
structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

def Frame.valid (f : Frame) : Bool := decide (f.lo ≤ f.hi)

/-- Prison term range in months. -/
structure PrisonRange where
  minMonths : Nat
  maxMonths : Nat
  deriving DecidableEq, Repr

/-- Day-fine range. -/
structure FineRange where
  minDays : Nat
  maxDays : Nat
  deriving DecidableEq, Repr

/-- Penalty for crimes punished with prison for natural persons and multa for legal persons. -/
structure Pena where
  naturalPerson : PrisonRange
  legalPerson : FineRange
  deriving DecidableEq, Repr

/-- Penalty "prisão até ... ou multa até ...", alternative, for anyone. -/
structure AltPena where
  prisonMaxMonths : Nat
  fineMaxDays : Nat
  deriving DecidableEq, Repr

/-! #### Art. 22, 23, 26 -/

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 22 n.º 2 b): the condition of dispensing the penalty that tax and surcharges were paid, or unjustified benefits returned, up to the accusation. -/
def rgit22PaidBeforeAccusation (paidOn accusationOn : Date) : Bool := decide (paidOn ≤ accusationOn)

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 23 n.º 2: simple contra-ordenação, maximum of the coima not above 5750 EUR (and not expressly qualified grave, see n.º 3). -/
def art23Simple (maxCoima : Cents) (expresslyGrave : Bool) : Bool :=
  decide (maxCoima ≤ eur 5750) && !expresslyGrave

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 23 n.º 3: grave contra-ordenação, maximum above 5750 EUR, or expressly qualified as such whatever the coima. -/
def art23Grave (maxCoima : Cents) (expresslyGrave : Bool) : Bool :=
  decide (maxCoima > eur 5750) || expresslyGrave

theorem art23_simple_iff_not_grave (m : Cents) (e : Bool) : art23Simple m e = !art23Grave m e := by
  have key : ∀ a b : Int, decide (a ≤ b) = !decide (b < a) := by
    intro a b
    by_cases h : b < a
    · have h' : ¬ a ≤ b := by omega
      simp [h, h']
    · have h' : a ≤ b := by omega
      simp [h, h']
  unfold art23Simple art23Grave
  cases e
  · simp only [Bool.not_false, Bool.and_true, Bool.or_false]
    exact key m (eur 5750)
  · simp

/-- Read literally, the two definitions both hold for a small coima that the law expressly calls grave. -/
theorem art23_literal_overlap :
    decide ((100 : Cents) ≤ eur 5750) = true ∧ art23Grave 100 true = true := by decide

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 26 n.º 1: ceilings of the coima for legal persons and equivalent entities: 165 000 EUR with intent, 45 000 EUR for negligence. -/
def art26CorporateCeiling (intent : Bool) : Cents := if intent then eur 165000 else eur 45000

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 26 n.º 3: the minimum coima to pay is 50 EUR, or 25 EUR where the coima is reduced. -/
def art26MinPayable (reduced : Bool) : Cents := if reduced then eur 25 else eur 50

theorem art26_negligence_ceiling_lower : art26CorporateCeiling false < art26CorporateCeiling true := by decide

/-! #### Art. 29, 31 -/

/-- Facts that block the reduction of RGIT art. 29 n.º 1. -/
structure Art29Facts where
  /-- day of the infraction -/
  practice : Date
  /-- day of the request to pay -/
  request : Date
  autoDeNoticiaRaised : Bool
  participacaoReceived : Bool
  denunciaReceived : Bool
  inspectionStarted : Bool

/-- Last day for the request of RGIT artigo 29 n.º 1 a): 30 days after the infraction, or the next
working day.
Source: DL 47344/1966 [anexo] art. 279 b), e) (vigor 1900-01-01). -/
def art29PromptLimit (practice : Date) : Date :=
  Date.ofDays (ccEnd calendario practice.toDays 30)

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 29 n.º 1 a) and b): a
coima paid at the agent's request is reduced to 12,5 % of the legal minimum (prompt request, and no
auto, participação, denúncia or inspection) or to 25 % (later request, and no auto, participação or
inspection; the text of b) omits the denúncia). Result in milli-percent. -/
def art29Rate (f : Art29Facts) : Option Rate :=
  if f.autoDeNoticiaRaised || f.participacaoReceived || f.inspectionStarted then none
  else if art29PromptLimit f.practice < f.request then some 25000
  else if f.denunciaReceived then none
  else some 12500

/-- Infraction of 2 March 2012: the 30th day is Sunday, 1 April. A request on Monday still pays
12,5 %, and one on Tuesday pays 25 %. -/
example :
    art29Rate ⟨⟨2012, 3, 2⟩, ⟨2012, 4, 2⟩, false, false, false, false⟩ = some 12500 ∧
      art29Rate ⟨⟨2012, 3, 2⟩, ⟨2012, 4, 3⟩, false, false, false, false⟩ = some 25000 := by
  decide +kernel

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 29 n.º 1: the reduced amount to pay, a percentage of the legal minimum (units of 10^-5 cent). -/
def art29ReducedAmount (legalMinimum : Cents) (f : Art29Facts) : Option Int :=
  (art29Rate f).map (fun r => scaled legalMinimum r)

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 31 n.º 1: when the coima varies with the tax, the minimum used for the reductions is 10 % of the tax due for a natural person and 20 % for a legal person (units of 10^-5 cent). -/
def art31LegalMinimum (taxDue : Cents) (legalPerson : Bool) : Int :=
  scaled taxDue (if legalPerson then 20000 else 10000)

theorem art31_legal_person_double (t : Cents) : art31LegalMinimum t true = 2 * art31LegalMinimum t false := by
  unfold art31LegalMinimum scaled; simp; omega

/-- The 25 % reduction pays exactly twice the 12,5 % one for the same minimum. -/
theorem art29_rate_b_is_double_a (m : Cents) (fa fb : Art29Facts)
    (ha : art29Rate fa = some 12500) (hb : art29Rate fb = some 25000) :
    art29ReducedAmount m fb = (art29ReducedAmount m fa).map (· * 2) := by
  simp [art29ReducedAmount, ha, hb, scaled]; omega

/-- A request within the 30 days, after a denúncia, gets no reduction. -/
theorem art29_prompt_payment_after_denuncia_no_reduction (practice request : Date)
    (h : ¬ art29PromptLimit practice < request) :
    art29Rate ⟨practice, request, false, false, true, false⟩ = none := by
  simp [art29Rate, h]

/-- ... but the same taxpayer waiting more than 30 days (same denúncia) gets the 25 % reduction
(reading: "participação" does not include "denúncia", as a) lists both). Not a finding: Lei 7/2021
replaced this text of the RGIT. -/
theorem art29_late_payment_beats_prompt_payment_after_denuncia :
    art29Rate ⟨⟨2012, 3, 2⟩, ⟨2012, 4, 2⟩, false, false, true, false⟩ = none ∧
      art29Rate ⟨⟨2012, 3, 2⟩, ⟨2012, 4, 3⟩, false, false, true, false⟩ = some 25000 := by
  decide +kernel

/-! #### Crimes: art. 87, 89, 95, 96, 97, 97-A, 104 -/

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 87 n.º 2: for an attribution of high value, prison from 1 to 5 years (natural persons), multa from 240 to 1200 days (legal persons). -/
def art87Penalty : Pena := ⟨⟨12, 60⟩, ⟨240, 1200⟩⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 87 n.º 2: the aggravated penalty applies when the attribution is of high value (a judgment input). -/
def art87Aggravated (highValue : Bool) : Bool := highValue

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 89 n.º 3: whoever leads, directs or belongs to the groups is punished with prison from 2 to 8 years, unless a more serious penalty applies under another criminal law. -/
def art89n3Penalty (moreSeriousPenaltyElsewhere : Bool) : Option PrisonRange :=
  if moreSeriousPenaltyElsewhere then none else some ⟨24, 96⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 95 n.º 1: transport under a suspensive regime is a crime only if the missing tax exceeds 15 000 EUR or, with no tax due, the customs value of the goods exceeds 50 000 EUR. -/
def art95IsCrimeByValue (taxMissing : Option Cents) (customsValue : Cents) : Bool :=
  match taxMissing with
  | some t => decide (t > eur 15000)
  | none => decide (customsValue > eur 50000)

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 95 n.º 1: penalty of prison up to 3 years or multa up to 360 days. -/
def art95Penalty : AltPena := ⟨36, 360⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 96 n.º 1: evasion of excise duties is a crime only if the missing tax exceeds 15 000 EUR or, with no tax due, the goods are worth more than 50 000 EUR net of tax. -/
def art96IsCrimeByValue (taxMissing : Option Cents) (netValueOfProducts : Cents) : Bool :=
  art95IsCrimeByValue taxMissing netValueOfProducts

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 96 n.º 2: putting a taxable vehicle into consumption by fraud is a crime if the missing tax exceeds 15 000 EUR. -/
def art96n2IsCrime (taxMissing : Cents) : Bool := decide (taxMissing > eur 15000)

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 96 n.º 1: penalty of prison up to 3 years or multa up to 360 days (the same for n.º 2). -/
def art96Penalty : AltPena := ⟨36, 360⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 97: the crimes of the previous articles carry prison from 1 to 5 years (natural) or multa from 240 to 1200 days (legal) when any of the circumstances a) to g) occurs. -/
def art97Penalty : Pena := ⟨⟨12, 60⟩, ⟨240, 1200⟩⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 97: the aggravated penalty applies if any aggravating circumstance occurs. -/
def art97Aggravated (circumstances : List Bool) : Bool := circumstances.any id

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 97-A n.º 1: prison from 1 to 5 years (natural) and multa from 240 to 1200 days (legal) for trading goods used for torture or the death penalty without authorization. -/
def art97APenalty : Pena := ⟨⟨12, 60⟩, ⟨240, 1200⟩⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 104 n.º 2: the penalty of n.º 1 also applies when the fraud used invoices for non-existent operations or with other values or parties, or the advantage exceeds 50 000 EUR. -/
def art104n2Applies (viaIrregularInvoices : Bool) (advantage : Cents) : Bool :=
  viaIrregularInvoices || decide (advantage > eur 50000)

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 104 n.º 3: if the advantage exceeds 200 000 EUR, prison from 2 to 8 years (natural) or multa from 480 to 1920 days (legal). -/
def art104n3Penalty : Pena := ⟨⟨24, 96⟩, ⟨480, 1920⟩⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 104 n.º 2 and 3: the penalty of the fiscal fraud: n.º 3 above 200 000 EUR; else the penalty of n.º 1 (input `penalty1`) if n.º 1 or n.º 2 applies; otherwise none. -/
def art104Penalty (penalty1 : Pena) (n1Applies viaIrregularInvoices : Bool) (advantage : Cents) : Option Pena :=
  if advantage > eur 200000 then some art104n3Penalty
  else if n1Applies || art104n2Applies viaIrregularInvoices advantage then some penalty1
  else none

/-- 200 000 EUR exactly is still the n.º 1 penalty; one cent more is the n.º 3 penalty. -/
theorem art104_cliff (p : Pena) :
    art104Penalty p true false (eur 200000) = some p ∧ art104Penalty p true false (eur 200000 + 1) = some art104n3Penalty := by
  unfold art104Penalty; simp [eur, art104n2Applies]

/-- The n.º 3 penalty is higher than the n.º 1 penalty of art. 97 (same text) at both ends and for both kinds of person. -/
theorem art104n3_above_art97 :
    art97Penalty.naturalPerson.minMonths < art104n3Penalty.naturalPerson.minMonths ∧
    art97Penalty.naturalPerson.maxMonths < art104n3Penalty.naturalPerson.maxMonths ∧
    art97Penalty.legalPerson.minDays < art104n3Penalty.legalPerson.minDays ∧
    art97Penalty.legalPerson.maxDays < art104n3Penalty.legalPerson.maxDays := by decide

/-- A crime of art. 95 with tax missing of exactly 15 000 EUR is not a crime by value (it falls under the coima of art. 108). -/
theorem art95_threshold_exclusive :
    art95IsCrimeByValue (some (eur 15000)) 0 = false ∧ art95IsCrimeByValue (some (eur 15000 + 1)) 0 = true ∧
    art95IsCrimeByValue none (eur 50000) = false ∧ art95IsCrimeByValue none (eur 50000 + 1) = true := by decide

/-- Crimes by value are monotone in the missing tax. -/
theorem art95_monotone_in_tax (a b : Cents) (h : a ≤ b) :
    art95IsCrimeByValue (some a) 0 = true → art95IsCrimeByValue (some b) 0 = true := by
  unfold art95IsCrimeByValue; simp [eur]
  have key : ∀ a b c : Int, a ≤ b → c < a → c < b := by intros; omega
  exact key a b _ h

/-! #### Coimas: art. 108 to 129 -/

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 108 n.º 1: coima from 250 to 165 000 EUR for the facts of artigos 92, 93 and 95 that are not a crime by value, or are negligent whatever the value. -/
def art108Frame : Frame := ⟨eur 250, eur 165000⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 108 n.º 1: the coima applies when the facts are not a crime by value, or independently of value when negligent. -/
def art108Applies (isCrimeByValue negligent : Bool) : Bool := !isCrimeByValue || negligent

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 109 n.º 1: coima from 500 to 165 000 EUR for the facts of artigo 96 that are not a crime by value, or negligent. -/
def art109n1Frame : Frame := ⟨eur 500, eur 165000⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 109 n.º 2 (and n.º 3): coima from 250 to 165 000 EUR for the listed facts. -/
def art109n2Frame : Frame := ⟨eur 250, eur 165000⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 109 n.º 5: the coimas of the previous numbers are halved when the products are taxed at zero rate. -/
def art109n5Halve (zeroRate : Bool) (f : Frame) : Frame :=
  if zeroRate then ⟨f.lo / 2, f.hi / 2⟩ else f

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 110 n.º 1: coima from 150 to 15 000 EUR for refusing to hand over books, accounts or documents, or goods, to the customs investigation authorities. -/
def art110Frame : Frame := ⟨eur 150, eur 15000⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 110-A: coima from 75 to 3750 EUR for late or missing customs declarations or documents. -/
def art110AFrame : Frame := ⟨eur 75, eur 3750⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 111: coima from 75 to 7500 EUR for wilful breach of the duty of cooperation (customs). -/
def art111Frame : Frame := ⟨eur 75, eur 7500⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 111-A: coima from 75 to 5750 EUR for customs omissions or inaccuracies not covered by the previous article. -/
def art111AFrame : Frame := ⟨eur 75, eur 5750⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 112 n.º 1: coima from 75 to 7500 EUR for acquiring goods of suspect origin without checking it. -/
def art112Frame : Frame := ⟨eur 75, eur 7500⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 113 n.º 1: coima from 375 to 75 000 EUR for wilfully refusing to hand over accounts or documents when it is not tax fraud. -/
def art113Frame : Frame := ⟨eur 375, eur 75000⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 114 n.º 2: negligent failure to hand over tax: coima between 15 % and half of the missing tax, never above the abstract maximum (an input). In units of 10^-5 cent: lower bound. -/
def art114n2Lo (missingTax : Cents) : Int := scaled missingTax 15000

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 114 n.º 2: upper bound, half of the missing tax, capped at the abstract maximum (units of 10^-5 cent). -/
def art114n2Hi (missingTax abstractMax : Cents) : Int := min (scaled missingTax 50000) (scaled abstractMax 100000)

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 114 n.º 6: coima from 75 to 2000 EUR for paying the tax in a way other than the legal one. -/
def art114n6Frame : Frame := ⟨eur 75, eur 2000⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 115: coima from 75 to 1500 EUR for negligently revealing or using tax secrecy. -/
def art115Frame : Frame := ⟨eur 75, eur 1500⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 116 n.º 1: coima from 150 to 3750 EUR for missing or late declarations for assessing the taxable income. -/
def art116Frame : Frame := ⟨eur 150, eur 3750⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 117 n.º 1: coima from 150 to 3750 EUR for late or missing delivery or exhibition of declarations or documents. -/
def art117n1Frame : Frame := ⟨eur 150, eur 3750⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 117 n.º 2: coima from 300 to 7500 EUR for missing or late declarations of start, change or cessation of activity and for registration declarations. -/
def art117n2Frame : Frame := ⟨eur 300, eur 7500⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 117 n.º 3: coima from 35 to 750 EUR for not displaying the tax-payment tags. -/
def art117n3Frame : Frame := ⟨eur 35, eur 750⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 117 n.º 4: coima from 75 to 375 EUR for late or missing NIF declarations of natural persons. -/
def art117n4Frame : Frame := ⟨eur 75, eur 375⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 117 n.º 5: coima from 500 to 10 000 EUR for not delivering the transfer-pricing documentation. -/
def art117n5Frame : Frame := ⟨eur 500, eur 10000⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 117 n.º 6: coima from 500 to 10 000 EUR for not delivering the elements of the Código do IRC art. 66 n.º 8. -/
def art117n6Frame : Frame := ⟨eur 500, eur 10000⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 118 n.º 1 and 2: coima from 750 EUR up to three times the tax not assessed, up to 37 500 EUR. Lower bound. -/
def art118Lo : Cents := eur 750

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 118 n.º 1 and 2: upper bound, triple of the tax not assessed, capped at 37 500 EUR (reading: the cap limits the triple). -/
def art118Hi (taxNotAssessed : Cents) : Cents := min (3 * taxNotAssessed) (eur 37500)

/-- For a tax not assessed below 250 EUR the frame of art. 118 is empty (lower bound above upper bound). -/
theorem art118_frame_empty_when_tax_small (t : Cents) (h : t < eur 250) : art118Hi t < art118Lo := by
  have key : ∀ t : Int, t < 250 * 100 → min (3 * t) (37500 * 100) < 750 * 100 := by intros; omega
  exact key t h

/-- From 250 EUR of tax the frame is non-empty. -/
theorem art118_frame_nonempty_from_250 (t : Cents) (h : eur 250 ≤ t) : art118Lo ≤ art118Hi t := by
  have key : ∀ t : Int, 250 * 100 ≤ t → 750 * 100 ≤ min (3 * t) (37500 * 100) := by intros; omega
  exact key t h

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 119 n.º 1: coima from 375 to 22 500 EUR for omissions or inaccuracies in declarations and tax documents. -/
def art119n1Frame : Frame := ⟨eur 375, eur 22500⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 119 n.º 4: coima from 35 to 750 EUR for inaccuracies or omissions in the NIF declarations of natural persons. -/
def art119n4Frame : Frame := ⟨eur 35, eur 750⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 120 n.º 1: coima from 225 to 22 500 EUR for the absence of the compulsory books or the export file model. -/
def art120Frame : Frame := ⟨eur 225, eur 22500⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 121 n.º 1: coima from 75 to 2750 EUR for accounting not organized per the standards or late. -/
def art121Frame : Frame := ⟨eur 75, eur 2750⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 122 n.º 1: coima from 75 to 750 EUR for not presenting books and records before use. -/
def art122Frame : Frame := ⟨eur 75, eur 750⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 123 n.º 1: coima from 150 to 3750 EUR for not issuing receipts or invoices, or issuing them late. -/
def art123n1Frame : Frame := ⟨eur 150, eur 3750⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 123 n.º 2: coima from 75 to 2000 EUR for not requiring invoices or receipts or not keeping them. -/
def art123n2Frame : Frame := ⟨eur 75, eur 2000⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 124 n.º 1: coima from 75 to 7500 EUR for not designating a tax representative (non-residents and those absent more than six months), or designation without the acceptance. -/
def art124n1Frame : Frame := ⟨eur 75, eur 7500⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 124 n.º 2: coima from 75 to 3750 EUR for the representative who does not identify the manager of assets or rights. -/
def art124n2Frame : Frame := ⟨eur 75, eur 3750⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 125 n.º 1: coima from 35 to 750 EUR for paying income under withholding without proof of the NIF. -/
def art125n1Frame : Frame := ⟨eur 35, eur 750⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 125 n.º 2: coima from 375 to 3750 EUR for not withholding when the exemption conditions exist but the proof was not given in time. -/
def art125n2Frame : Frame := ⟨eur 375, eur 3750⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 125-A: coima from 375 to 37 500 EUR for paying income of securities without the proof required. -/
def art125AFrame : Frame := ⟨eur 375, eur 37500⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 125-B: coima from 375 to 37 500 EUR for lacking proof of the declaration or of the intervention of the entities. -/
def art125BFrame : Frame := ⟨eur 375, eur 37500⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 126: coima from 375 to 37 500 EUR for transferring abroad income of non-residents without the tax paid or assured. -/
def art126Frame : Frame := ⟨eur 375, eur 37500⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 127 n.º 1 and 2: coima from 750 to 37 500 EUR for printing, supplying, acquiring or using relevant tax documents irregularly. -/
def art127Frame : Frame := ⟨eur 750, eur 37500⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 128 n.º 1: coima from 3750 to 37 500 EUR for creating, transferring or trading software built to prevent or alter the tax assessment. -/
def art128n1Frame : Frame := ⟨eur 3750, eur 37500⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 128 n.º 2: coima from 375 to 18 750 EUR for acquiring or using uncertified invoicing software. -/
def art128n2Frame : Frame := ⟨eur 375, eur 18750⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 129 n.º 1: coima from 270 to 27 000 EUR for not having a bank account where required. -/
def art129n1Frame : Frame := ⟨eur 270, eur 27000⟩

/-- Source: Lei 64-B/2011 [decreto] art. 155 (vigor 2012-01-01). RGIT artigo 129 n.º 2 and 3: coima from 180 to 4500 EUR for not moving funds through the bank account, or paying by other means than the legal ones. -/
def art129n2Frame : Frame := ⟨eur 180, eur 4500⟩

/-- All fixed coima frames of the article, with the classification of art. 23. -/
def fixedFrames : List Frame :=
  [art108Frame, art109n1Frame, art109n2Frame, art110Frame, art110AFrame, art111Frame, art111AFrame, art112Frame,
   art113Frame, art114n6Frame, art115Frame, art116Frame, art117n1Frame, art117n2Frame, art117n3Frame, art117n4Frame,
   art117n5Frame, art117n6Frame, art119n1Frame, art119n4Frame, art120Frame, art121Frame, art122Frame, art123n1Frame,
   art123n2Frame, art124n1Frame, art124n2Frame, art125n1Frame, art125n2Frame, art125AFrame, art125BFrame, art126Frame,
   art127Frame, art128n1Frame, art128n2Frame, art129n1Frame, art129n2Frame]

theorem fixedFrames_all_valid : fixedFrames.all Frame.valid = true := by decide

/-- The frames of art. 111-A (maximum 5750 EUR) and 111 (7500 EUR) fall on the two sides of the art. 23 boundary. -/
theorem art23_boundary_111 :
    art23Simple art111AFrame.hi false = true ∧ art23Grave art111Frame.hi false = true := by decide

/-- Frames whose minimum is below the general floor of art. 26 n.º 3 (50 EUR). -/
theorem rgit_minimum_below_general_floor :
    (fixedFrames.filter (fun f => decide (f.lo < art26MinPayable false))) =
      [art117n3Frame, art119n4Frame, art125n1Frame] := by decide

/-- The halving of art. 109 n.º 5 is exact for the frames of n.º 1 and 2. -/
theorem art109n5_halving_exact :
    art109n5Halve true art109n1Frame = ⟨eur 250, eur 82500⟩ ∧ art109n5Halve true art109n2Frame = ⟨eur 125, eur 82500⟩ := by
  decide

/-! ### Art. 162, 164 -/

/-- Source: Lei 64-B/2011 [decreto] art. 162 (vigor 1900-01-01). RFAI 2009 stays in force until 31 December 2012. -/
def art162RfaiInForce (d : Date) : Bool := decide (d ≤ ⟨2012, 12, 31⟩)

/-- Source: Lei 64-B/2011 [decreto] art. 164 (vigor 1900-01-01). The change to SIFIDE II art. 6 n.º 3 applies only to tax periods beginning on or after 1 January 2012. -/
def art164NewRuleApplies (periodStart : Date) : Bool := decide ((⟨2012, 1, 1⟩ : Date) ≤ periodStart)

/-- Source: Lei 64-B/2011 [decreto] art. 164 (vigor 1900-01-01). Applications for tax periods before 2012 must be submitted by the end of July 2012. -/
def art164CandidacyDeadline : Date := monthEnd 2012 7

/-- Source: Lei 64-B/2011 [decreto] art. 164 (vigor 1900-01-01). A candidacy for a period beginning before 2012 is on time iff submitted by 31 July 2012; for later periods this article sets no deadline. -/
def art164CandidacyOnTime (periodStart submittedOn : Date) : Bool :=
  art164NewRuleApplies periodStart || decide (submittedOn ≤ art164CandidacyDeadline)

theorem art164_deadline_is_31_july : art164CandidacyDeadline = ⟨2012, 7, 31⟩ := by decide

/-! ### Art. 166 -/

/-- Source: Lei 64-B/2011 [decreto] art. 166 (vigor 1900-01-01). RERT III artigo 2 n.º 2 b): the rate of 7,5 % (milli-percent). -/
def rert3Rate : Rate := 7500

/-- Source: Lei 64-B/2011 [decreto] art. 166 (vigor 1900-01-01). RERT III artigo 2 n.º 2 b) and n.º 3: the amount to pay is 7,5 % of the value of the declared assets (units of 10^-5 cent); it is not deductible nor creditable against any other tax. -/
def rert3Payment (declaredValue : Cents) : Int := scaled declaredValue rert3Rate

/-- The kinds of asset valued by RERT III artigo 3, each with the datum the rule asks for. -/
inductive Rert3Asset where
  | deposit (balance : Cents)
  | listed (lastQuote : Cents)
  | fundUnitOrLifeInsuranceLinkedToFund (redemptionValue : Cents)
  | lifeCapitalization (capitalizedValue : Cents)
  | other (stampDutyValue acquisitionCost : Cents)

/-- Source: Lei 64-B/2011 [decreto] art. 166 (vigor 1900-01-01). RERT III artigo 3 a) to e): value at 31 December 2010: deposit balance; last quote; redemption value; capitalized value; otherwise the greater of the stamp-duty value and the acquisition cost. -/
def rert3Value : Rert3Asset → Cents
  | .deposit b => b
  | .listed q => q
  | .fundUnitOrLifeInsuranceLinkedToFund r => r
  | .lifeCapitalization c => c
  | .other s c => max s c

/-- Source: Lei 64-B/2011 [decreto] art. 166 (vigor 1900-01-01). RERT III artigo 2 n.º 2 b) and artigo 3: total declared value, the sum of the asset values. -/
def rert3DeclaredValue (assets : List Rert3Asset) : Cents := (assets.map rert3Value).foldl (· + ·) 0

/-- Source: Lei 64-B/2011 [decreto] art. 166 (vigor 1900-01-01). RERT III artigo 5 n.º 2 and 3: the declaration is due by 30 June 2012; payment together with it or within 10 days after the declaration was received. -/
def rert3OnTime (declaredOn paidOn : Date) : Bool :=
  decide (declaredOn ≤ ⟨2012, 6, 30⟩) && decide (declaredOn ≤ paidOn) &&
    decide (paidOn.toDays ≤ ccEnd calendario declaredOn.toDays 10)

/-- A procedure as it stands on the day the RERT III declaration is filed. -/
structure Rert3Procedure where
  started : Bool
  knownToTaxpayer : Bool
  coversAssets : Bool

/-- Source: Lei 64-B/2011 [decreto] art. 166 (vigor 1900-01-01). RERT III artigo 4 n.º 3: a
procedure defeats the effects if it has begun, the taxpayer already knows of it under the law and it
covers assets that could benefit. -/
def Rert3Procedure.bars (p : Rert3Procedure) : Bool :=
  p.started && p.knownToTaxpayer && p.coversAssets

/-- Source: Lei 64-B/2011 [decreto] art. 166 (vigor 1900-01-01). RERT III artigo 4 n.º 3: the
effects occur unless the assessment procedure, or the criminal or contra-ordenação one, bars
them. -/
def rert3EffectsAvailable (assessment penal : Rert3Procedure) : Bool :=
  !assessment.bars && !penal.bars

/-- An inspection already open and not yet notified leaves the effects; once known, it does not. -/
example : rert3EffectsAvailable ⟨true, false, true⟩ ⟨false, false, false⟩ = true ∧
    rert3EffectsAvailable ⟨true, true, true⟩ ⟨false, false, false⟩ = false ∧
    rert3EffectsAvailable ⟨false, false, false⟩ ⟨true, true, true⟩ = false := by decide

/-- Source: Lei 64-B/2011 [decreto] art. 166 (vigor 1900-01-01). RERT III artigo 4 n.º 1: effects of the declaration and payment: extinction of the tax obligations of periods ended up to 2010-12-31, exclusion of liability for related infractions, proof for LGT art. 89-A n.º 3. -/
structure Rert3Effects where
  taxObligationsExtinguished : Bool
  infractionLiabilityExcluded : Bool
  sufficientProofForLgt89A : Bool

/-- Source: Lei 64-B/2011 [decreto] art. 166 (vigor 1900-01-01). RERT III artigo 4 n.º 1 and 3: all three effects occur iff the declaration and payment were on time and the effects are available. -/
def rert3EffectsOf (declaredOn paidOn : Date) (assessment penal : Rert3Procedure) : Rert3Effects :=
  let ok := rert3OnTime declaredOn paidOn && rert3EffectsAvailable assessment penal
  ⟨ok, ok, ok⟩

/-- Source: Lei 64-B/2011 [decreto] art. 166 (vigor 1900-01-01). RERT III artigo 4 n.º 2: for income of periods beginning on or after 2011-01-01 the acquisition value is the declared value and the acquisition date is 31 December 2010. -/
def rert3AcquisitionDate : Date := ⟨2010, 12, 31⟩

/-- Source: Lei 64-B/2011 [decreto] art. 166 (vigor 1900-01-01). RERT III artigo 5 n.º 6 and 7: a
bank other than the Banco de Portugal sends the declaration within 10 business days of its delivery
(`since`), and the money within 10 of the payment. -/
def rert3BankForwardingOnTime (since doneOn : Date) : Bool :=
  decide (doneOn.toDays ≤ cpaEnd calendario false since.toDays 10)

/-- From Wednesday, 2 May 2012, the 10th business day is 16 May. -/
example : rert3BankForwardingOnTime ⟨2012, 5, 2⟩ ⟨2012, 5, 16⟩ = true ∧
    rert3BankForwardingOnTime ⟨2012, 5, 2⟩ ⟨2012, 5, 17⟩ = false := by
  decide +kernel

/-- Source: Lei 64-B/2011 [decreto] art. 166 (vigor 1900-01-01). RERT III artigo 6: missing, omitted or inaccurate declaration: surcharge of 60 % of the tax that would be due on the income of the undeclared assets (units of 10^-5 cent). -/
def rert3Surcharge (taxOnUndeclaredIncome : Cents) : Int := scaled taxOnUndeclaredIncome 60000

/-- The tax plus the surcharge is 160 % of the tax. -/
theorem rert3_total_is_160_percent (t : Cents) : t * 100000 + rert3Surcharge t = scaled t 160000 := by
  have key : ∀ t : Int, t * 100000 + t * 60000 = t * 160000 := by intros; omega
  exact key t

/-- Paying on the day of the declaration, or 10 days later, is on time; 11 days later is not. -/
theorem rert3_payment_window :
    rert3OnTime ⟨2012, 5, 2⟩ ⟨2012, 5, 12⟩ = true ∧
      rert3OnTime ⟨2012, 5, 2⟩ ⟨2012, 5, 13⟩ = false := by
  decide +kernel

/-- Declared on 28 June 2012, the 10th day is Sunday, 8 July: a payment of the 9th is on time. -/
example : rert3OnTime ⟨2012, 6, 28⟩ ⟨2012, 7, 9⟩ = true ∧
    rert3OnTime ⟨2012, 6, 28⟩ ⟨2012, 7, 10⟩ = false := by
  decide +kernel

/-- A declaration filed on 1 July 2012 is late whatever the payment. -/
theorem rert3_declaration_after_deadline_late :
    rert3OnTime ⟨2012, 7, 1⟩ ⟨2012, 7, 1⟩ = false := by decide +kernel

/-! ### Art. 172 -/

/-- Taxes in which the deduction authorized by art. 172 n.º 2 h) may be created. -/
inductive DeductionTax where
  | irs
  | imi
  | iuc
  deriving DecidableEq

/-- Source: Lei 64-B/2011 [decreto] art. 172 n.º 2 h) (vigor 1900-01-01). A deduction created under the authorization must be in IRS, IMI or IUC, be at most 5 % of the IVA borne and effectively paid, and be subject to a maximum limit (an input). -/
def art172DeductionAuthorized (_tax : DeductionTax) (deduction ivaBorneAndPaid maxLimit : Cents) : Bool :=
  decide (deduction * 100000 ≤ scaled ivaBorneAndPaid 5000) && decide (deduction ≤ maxLimit)

theorem art172_five_percent_boundary :
    art172DeductionAuthorized .irs 5 100 1000 = true ∧ art172DeductionAuthorized .irs 6 100 1000 = false := by decide

/-! ### Art. 173 -/

/-- Source: Lei 64-B/2011 [decreto] art. 173 n.º 2 (vigor 1900-01-01). Deadline of the IGCP verification of non-residence: the payment date, or 60 days after it when the beneficial owner is not known on that date. -/
def art173VerificationDeadline (paymentDate : Date) (beneficialOwnerKnownAtPayment : Bool) : Date :=
  if beneficialOwnerKnownAtPayment then paymentDate
  else Date.ofDays (ccEnd calendario paymentDate.toDays 60)

/-- Paid on 25 April 2012, the 60th day is Sunday, 24 June. -/
example : art173VerificationDeadline ⟨2012, 4, 25⟩ false = ⟨2012, 6, 25⟩ := by decide +kernel

/-- Source: Lei 64-B/2011 [decreto] art. 173 n.º 1 and 2 (vigor 1900-01-01). Interest on Schuldscheindarlehen loans of the IGCP from abroad is exempt from IRS or IRC if the creditor is a non-resident without a permanent establishment to which the loan is imputed and the IGCP verified this by the deadline. -/
def art173Exempt (isSchuldscheinLoanOfIgcp creditorNonResident loanImputedToPermanentEstablishment : Bool)
    (paymentDate : Date) (beneficialOwnerKnownAtPayment : Bool) (verifiedOn : Option Date) : Bool :=
  isSchuldscheinLoanOfIgcp && creditorNonResident && !loanImputedToPermanentEstablishment &&
    match verifiedOn with
    | some v => decide (v ≤ art173VerificationDeadline paymentDate beneficialOwnerKnownAtPayment)
    | none => false

/-! ### Art. 179 -/

/-- Source: Lei 64-B/2011 [decreto] art. 179 n.º 1 and 2 (vigor 1900-01-01). IVA refund of IPSS and Santa Casa under DL 20/90 art. 2 n.º 1 a), b), revived for 2012 only: 50 % of the IVA borne, or the full IVA borne for the operations of Lei 55-A/2010 art. 130 n.º 2. Result in units of 10^-5 cent; `none` outside 2012. -/
def art179Refund (year : Nat) (operationOfLaw55A2010Art130n2 : Bool) (ivaBorne : Cents) : Option Int :=
  if year == 2012 then some (scaled ivaBorne (if operationOfLaw55A2010Art130n2 then 100000 else 50000)) else none

theorem art179_exception_double (iva : Cents) :
    art179Refund 2012 true iva = (art179Refund 2012 false iva).map (· * 2) := by
  simp [art179Refund, scaled]; omega

/-! ### Art. 193 -/

/-- Source: Lei 64-B/2011 [decreto] art. 193 n.º 2 (vigor 1900-01-01). Minimum of the coima: five times the taxa moderadora, never below 50 EUR. -/
def art193Min (taxa : Cents) : Cents := max (5 * taxa) (eur 50)

/-- Source: Lei 64-B/2011 [decreto] art. 193 n.º 2 (vigor 1900-01-01). Maximum of the coima: five times the minimum, within the ceiling of RGCO art. 17 (input `rgcoCap`). -/
def art193Max (taxa rgcoCap : Cents) : Cents := min (5 * art193Min taxa) rgcoCap

/-- Source: Lei 64-B/2011 [decreto] art. 193 n.º 2 and 3 (vigor 1900-01-01). A coima is inside the frame if it is at least the minimum and at most the maximum; for negligence the maximum is reduced by one third (`3 * fine <= 2 * max`). -/
def art193FineWithin (taxa rgcoCap fine : Cents) (negligent : Bool) : Bool :=
  decide (art193Min taxa ≤ fine) &&
    (if negligent then decide (3 * fine ≤ 2 * art193Max taxa rgcoCap) else decide (fine ≤ art193Max taxa rgcoCap))

/-- Source: Lei 64-B/2011 [decreto] art. 193 n.º 5 and 6 (vigor 1900-01-01). The taxa is due 10 days after the interpelação; the auto de notícia must be drawn up within the 60 days after that limit. -/
def art193AutoDeadline (interpelation : Date) : Date :=
  Date.ofDays (ccEnd calendario (ccEnd calendario interpelation.toDays 10) 60)

/-- Asked to pay on 5 April 2012: the 10th day is a Sunday, so the 60 days run from 16 April. -/
example : art193AutoDeadline ⟨2012, 4, 5⟩ = ⟨2012, 6, 15⟩ := by decide +kernel

/-- Source: Lei 64-B/2011 [decreto] art. 193 n.º 8 (vigor 1900-01-01). The coima is split 40 % to the State, 35 % to the entity drawing up the auto, 25 % to the DGCI (units of 10^-5 cent). -/
def art193Split (fine : Cents) : Int × Int × Int := (scaled fine 40000, scaled fine 35000, scaled fine 25000)

theorem art193_split_sums_to_whole (f : Cents) :
    (art193Split f).1 + (art193Split f).2.1 + (art193Split f).2.2 = f * 100000 := by
  unfold art193Split scaled; simp; omega

/-- With no ceiling effect, the maximum is 25 times the taxa or 250 EUR, whichever is higher. -/
theorem art193_max_uncapped (taxa : Cents) : art193Max taxa (eur 1000000000) ≥ eur 250 ∨ art193Max taxa (eur 1000000000) = 5 * art193Min taxa := by
  have key : ∀ x : Int, min (5 * max x (50 * 100)) (1000000000 * 100) ≥ 250 * 100 := by intros; omega
  exact Or.inl (key (5 * taxa))

theorem art193_min_at_least_50 (taxa : Cents) : eur 50 ≤ art193Min taxa := by
  have key : ∀ x y : Int, y ≤ max x y := by intros; omega
  exact key (5 * taxa) (eur 50)

/-- A coima of exactly the minimum is always in the frame when the cap allows the minimum. -/
theorem art193_min_within (taxa rgcoCap : Cents) (h : art193Min taxa ≤ art193Max taxa rgcoCap) :
    art193FineWithin taxa rgcoCap (art193Min taxa) false = true := by
  unfold art193FineWithin; simp [h]

/-! ### Art. 197, 199, 200 -/

/-- Source: Lei 64-B/2011 [decreto] art. 197 n.º 2 (vigor 1900-01-01); DL 442/1991 [anexo] art. 72
n.º 1 b) (vigor 2015-04-07). The câmara decides within 60 working days of the verification of the
desafectação. -/
def art197Deadline (desafectacaoDate : Date) : Date :=
  Date.ofDays (cpaEnd calendario false desafectacaoDate.toDays 60)

/-- Verified on 1 March 2012: Good Friday, 25 April and 1 May do not count. -/
example : art197Deadline ⟨2012, 3, 1⟩ = ⟨2012, 5, 29⟩ := by decide +kernel

/-- Source: Lei 64-B/2011 [decreto] art. 197 n.º 2 (vigor 1900-01-01). The deliberation is in time if taken by that deadline. -/
def art197InTime (desafectacaoDate deliberatedOn : Date) : Bool := decide (deliberatedOn ≤ art197Deadline desafectacaoDate)

/-- Source: Lei 64-B/2011 [decreto] art. 199 n.º 1 (vigor 1900-01-01). A deposit existing at the CGD on 2004-01-01 and not yet transferred is transferred at once to the IGFIJ, without any formality. -/
def art199MustTransferNow (existedOn20040101 alreadyTransferred : Bool) : Bool := existedOn20040101 && !alreadyTransferred

/-- Source: Lei 64-B/2011 [decreto] art. 199 n.º 2 (vigor 1900-01-01). For deposits found later, the IGFIJ may notify the CGD, which has 30 days to transfer. -/
def art199TransferDeadline (notifiedOn : Date) : Date :=
  Date.ofDays (ccEnd calendario notifiedOn.toDays 30)

/-- Notified on 2 March 2012, the 30th day is Sunday, 1 April. -/
example : art199TransferDeadline ⟨2012, 3, 2⟩ = ⟨2012, 4, 2⟩ := by decide +kernel

/-- The last day of the five years counted from the notification of the right to claim the refund,
passed from a Sunday or holiday.

Source: Lei 64-B/2011 [decreto] art. 200 n.º 1 (vigor 1900-01-01);
DL 47344/1966 [anexo] arts. 279 c), e) and 296 (vigor 1900-01-01). -/
def art200LastDay (notifiedOn : Date) : Date := passaFim (addYears notifiedOn 5)

/-- Source: Lei 64-B/2011 [decreto] art. 200 n.º 1 and 2 (vigor 1900-01-01). The right to a refund of sums deposited in judicial proceedings prescribes after five years, unless a special rule says otherwise; the sums then pass to the IGFIJ. -/
def art200Prescribed (specialRuleOtherwise : Bool) (notifiedOn today : Date) : Bool :=
  !specialRuleOtherwise && decide (art200LastDay notifiedOn < today)

theorem art200_boundary :
    art200Prescribed false ⟨2020, 3, 1⟩ ⟨2025, 3, 1⟩ = false ∧
    art200Prescribed false ⟨2020, 3, 1⟩ ⟨2025, 3, 2⟩ = true := by
  decide +kernel

/-- Notified on 9 March 2020: the five years end on Sunday, 9 March 2025, so Monday is still in
time. -/
example : [10, 11].map (fun d => art200Prescribed false ⟨2020, 3, 9⟩ ⟨2025, 3, d⟩) =
    [false, true] := by
  decide +kernel

/-- A special rule always defeats the prescription of this article. -/
theorem art200_special_rule_prevails (n t : Date) : art200Prescribed true n t = false := by
  simp [art200Prescribed]

/-! ### Art. 202 -/

/-- The option of art. 202 n.º 3: which payment to suspend. -/
inductive Art202Option where
  | suspendRemuneration
  | suspendPension
  deriving DecidableEq, Repr

/-- Source: Lei 64-B/2011 [decreto] art. 202 n.º 3 (vigor 1900-01-01). The option is communicated within 10 days of the entry into force. -/
def art202OptionDeadline (entryIntoForce : Date) : Date :=
  Date.ofDays (ccEnd calendario entryIntoForce.toDays 10)

/-- Source: Lei 64-B/2011 [decreto] art. 202 n.º 3 (vigor 1900-01-01). Beneficiaries already in function at entry into force must opt, except those who already opted under Lei 55-A/2010 art. 173. -/
def art202MustOpt (inFunctionsAtEntryIntoForce alreadyOptedUnderOldRegime : Bool) : Bool :=
  inFunctionsAtEntryIntoForce && !alreadyOptedUnderOldRegime

/-- Source: Lei 64-B/2011 [decreto] art. 202 n.º 3, 4 and 5 (vigor 1900-01-01). What is suspended in a situation of cumulation: the option if communicated in time (the remuneration is suspended only if so chosen, n.º 4); with no option, the pension (n.º 5). -/
def art202Suspended (entryIntoForce : Date) (option : Option (Art202Option × Date)) : Art202Option :=
  match option with
  | some (o, communicatedOn) => if communicatedOn ≤ art202OptionDeadline entryIntoForce then o else .suspendPension
  | none => .suspendPension

theorem art202_default_is_pension (e : Date) : art202Suspended e none = .suspendPension := by
  simp [art202Suspended]

/-- An option for the remuneration communicated one day late is ignored and the pension is suspended (reading). -/
theorem art202_late_option_ignored :
    art202Suspended ⟨2012, 1, 1⟩ (some (.suspendRemuneration, ⟨2012, 1, 12⟩)) = .suspendPension ∧
    art202Suspended ⟨2012, 1, 1⟩ (some (.suspendRemuneration, ⟨2012, 1, 11⟩)) =
      .suspendRemuneration := by
  decide +kernel

/-! ### Art. 206 -/

/-- Source: Lei 64-B/2011 [decreto] art. 206 (vigor 1900-01-01). The new alínea e) of DL 280/2007 art. 61 n.º 1 applies to occupations constituted more than five years before the entry into force of this law. -/
def art206Applies (occupationConstitutedOn entryIntoForce : Date) : Bool :=
  decide (addYears occupationConstitutedOn 5 < entryIntoForce)

theorem art206_boundary :
    art206Applies ⟨2007, 1, 1⟩ ⟨2012, 1, 1⟩ = false ∧ art206Applies ⟨2007, 1, 1⟩ ⟨2012, 1, 2⟩ = true := by decide

/-! ### Art. 208 -/

/-- Source: Lei 64-B/2011 [decreto] art. 208 n.º 2 (vigor 1900-01-01). When the agreed or the effective payment term exceeds 60 days, management must contact the supplier proposing renegotiation. -/
def art208MustProposeRenegotiation (agreedDays effectiveDays : Nat) : Bool := decide (60 < agreedDays) || decide (60 < effectiveDays)

/-- Source: Lei 64-B/2011 [decreto] art. 208 n.º 4 (vigor 1900-01-01). Payments follow the chronological order of the debts: the debt dates of the payments, in the order paid, never decrease. -/
def art208Chronological : List Date → Bool
  | a :: b :: rest => decide (a ≤ b) && art208Chronological (b :: rest)
  | _ => true

/-- Source: Lei 64-B/2011 [decreto] art. 208 n.º 7 (vigor 1900-01-01). The IGF publishes the summary
by the end of the month following the semester (1 ends in June, 2 in December), or the next working
day; `none` for any other number. -/
def art208IgfDeadline (year semester : Nat) : Option Date :=
  match semester with
  | 1 => some (passaFim (monthEnd year 7))
  | 2 => some (passaFim (monthEnd (year + 1) 1))
  | _ => none

/-- There is no third semester. -/
example : art208IgfDeadline 2012 3 = none ∧ art208IgfDeadline 2012 0 = none := by decide

/-- Source: Lei 64-B/2011 [decreto] art. 208 n.º 8 (vigor 1900-01-01). The tables on the situation at 31 December 2011 are published by the end of March 2012. -/
def art208FirstPublicationDeadline : Date := monthEnd 2012 3

/-- Source: Lei 64-B/2011 [decreto] art. 208 n.º 9 (vigor 1900-01-01). Managers are financially and
disciplinarily liable when they had or could reach funds and did not pay the suppliers as stated in
n.º 1 or did not create the conditions. -/
def art208ManagerLiable (hadOrCouldAccessFunds paidAsRequired createdConditions : Bool) : Bool :=
  hadOrCouldAccessFunds && (!paidAsRequired || !createdConditions)

/-- With funds, not paying is enough, even with the conditions created. -/
example : art208ManagerLiable true false true = true ∧ art208ManagerLiable true true false = true ∧
    art208ManagerLiable true true true = false ∧
    art208ManagerLiable false false false = false := by decide

/-- Source: Lei 64-B/2011 [decreto] art. 208 n.º 10 (vigor 1900-01-01). The borrowing authorization of art. 95 may be used up to 1 000 000 000 EUR for regularizing supplier debts. -/
def art208BorrowingWithinLimit (used : Cents) : Bool := decide (used ≤ eur 1000000000)

/-- The two deadlines of 2012 are open days. -/
theorem art208_igf_deadlines_2012 :
    art208IgfDeadline 2012 1 = some ⟨2012, 7, 31⟩ ∧
      art208IgfDeadline 2012 2 = some ⟨2013, 1, 31⟩ := by
  decide +kernel

theorem art208_chronological_example :
    art208Chronological [⟨2011, 1, 5⟩, ⟨2011, 1, 5⟩, ⟨2011, 3, 1⟩] = true ∧
    art208Chronological [⟨2011, 3, 1⟩, ⟨2011, 1, 5⟩] = false := by decide

/-! ### Art. 211, 212 -/

/-- Source: Lei 64-B/2011 [decreto] art. 211 (vigor 1900-01-01). In 2012, out of the IVA revenue from the revocation of verbas 2.12 and 2.16, up to 200 000 000 EUR go to the Programa de Emergência Social and up to 30 000 000 EUR to the extraordinary energy support, both earmarked for social security. -/
def art211Valid (year : Nat) (emergencyProgram energySupport ivaRevenue : Cents) : Bool :=
  year == 2012 && decide (0 ≤ emergencyProgram) && decide (0 ≤ energySupport) &&
    decide (emergencyProgram ≤ eur 200000000) && decide (energySupport ≤ eur 30000000) &&
    decide (emergencyProgram + energySupport ≤ ivaRevenue)

/-- The most that can be earmarked in total is the smaller of the revenue and 230 000 000 EUR. -/
theorem art211_total_bounded (a b r : Cents) (h : art211Valid 2012 a b r = true) :
    a + b ≤ min r (eur 230000000) := by
  unfold art211Valid at h; simp at h
  have key : ∀ a b r m n : Int, a ≤ m → b ≤ n → a + b ≤ r → a + b ≤ min r (m + n) := by intros; omega
  have hsum : eur 230000000 = eur 200000000 + eur 30000000 := by decide
  rw [hsum]
  exact key a b r _ _ h.1.1.2 h.1.2 h.2

/-- Source: Lei 64-B/2011 [decreto] art. 212 (vigor 1900-01-01). The 5 % variable IRS share of the local authorities of the autonomous regions is deducted from the IRS collected in that region (units of 10^-5 cent). -/
def art212LocalShare (irsCollectedInRegion : Cents) : Int := scaled irsCollectedInRegion 5000

/-- Source: Lei 64-B/2011 [decreto] art. 212 (vigor 1900-01-01). What remains of the IRS collected
in the region after the local authorities' 5 % share is deducted (units of 10^-5 cent). -/
def art212RegionRemainder (irsCollectedInRegion : Cents) : Int := irsCollectedInRegion * 100000 - art212LocalShare irsCollectedInRegion

theorem art212_remainder_is_95_percent (c : Cents) : art212RegionRemainder c = scaled c 95000 := by
  unfold art212RegionRemainder art212LocalShare scaled; omega

end Law.Acts.Lei_64_B_2011.P003
