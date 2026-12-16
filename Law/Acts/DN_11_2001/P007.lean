import Law.Common

/-!
# DN 11/2001 — Regulation of support to fishing-port investment projects (anexo), batch 007

Articles formalized (all `[anexo]`): 5 (access conditions), 6 (selection formula), 8 (sectoral
evaluation), 9 (eligible expenses, 12 % cap on general costs), 10 (ineligible expenses), 11 (IFOP
rate), 12 (application deadlines), 13 (90-day decision deadline), 14 (contract and payment rules),
15 (promoter obligations with deadlines and minimum durations).

Modelling choices
* Money in cents, rates as integer percentages compared by cross-multiplication (no rounding: the
  text never says how to round).
* Scores (art. 6, 8) are `Nat` points; AF is kept in tenths of a point (`af10 = 4·AT + 6·AS`).
* Periods in days are counted as calendar days on `Date.addDays`; whether a business-day regime
  applies is not stated in the text and is left out. Periods in years (art. 15) use `addYears`
  (same day and month; 29 Feb in a non-leap target year becomes 28 Feb — a modelling choice).
* Judgment calls ("viabilidade económica suficiente", "cumprimento das disposições legais em
  matéria de ambiente", "não lhe é imputável", "indispensáveis") are `Bool` inputs.
* "Sempre que aplicáveis" (art. 5 n.º 1) is encoded per alínea: b) only for modernisation projects,
  c) for new units / adaptation except projects of art. 3 f), d) for changes in establishments with
  a veterinary control number; a) and e) carry an explicit `applicable` input.
* Art. 13 n.º 4 "interrompido": interruption is read as restarting the full 90 days from the day of
  the (last) request; the alternative (restart on the reply) is just a later `restart` input.
* Art. 10 r) "realizadas e pagas antes de 22 de Dezembro de 1999" is read literally: excluded only
  if both incurred and paid before that date.

Findings: none.

Notes (not findings)
* Art. 6 n.º 3 excludes candidaturas with fewer than 50 points "em qualquer das valências", but by
  art. 8 n.os 2–3 the sectoral evaluation AS is never below 55, so the AS limb is dead
  (`as_never_excluded`); only the AT limb can bite. Any non-excluded candidatura has AF ≥ 50
  (`af_floor`).
* Art. 9 q) caps general costs at "12% das despesas elegíveis"; n.º 2 fixes the base as the other
  alíneas, removing the circularity. The cap is therefore 12/112 (≈ 10,7 %) of the eligible total
  (`general_costs_share_of_total`).
* Art. 12 n.º 4 lets the promoter excuse non-response only "no prazo referido no número anterior",
  i.e. inside the response period itself, whereas art. 14 n.º 2 gives 15 further days after the
  contract period (`art12_excuse_window_inside`, `art14_excuse_window_after`). Coherent as written.
* Art. 12 n.º 5 (closing date 30 June 2006) is spent; encoded anyway.
* Art. 14 n.º 6: with no advances, every non-final instalment schedule leaves at least 10 % of the
  support for the last one (`nonfinal_paid_le_90`).
* Left out: the competence rules of arts. 12 n.os 1–2 and 13 n.os 1–3, 5; the expense categories of
  art. 9 a)–p), r) as descriptions (they are an enumeration input `Art9Cat`); the content of anexo I
  (art. 8 n.º 1) beyond the bounds of n.os 2–3; the despacho of art. 13 n.º 3 (art. 11 n.º 2 rate
  is a parameter); the non-deadline obligations of art. 15 a), b), d)–f), h), l), m).
-/

namespace Law.Acts.DN_11_2001.P007

open Law

/-! ## Art. 5 — access conditions -/

/-- Kind of project, as relevant to art. 5 n.º 1 b)–c). -/
inductive ProjectKind
  | modernisation
  | newUnitOrAdaptation
  | other
  deriving DecidableEq, Repr

/-- Facts of a candidatura relevant to art. 5. -/
structure Candidate where
  kind : ProjectKind
  isArt3f : Bool                         -- project of art. 3 f) (exempt from 5 n.º 1 c))
  portViabilityApplicable : Bool
  portViabilityProven : Bool             -- a) proven by the port authority
  hasVetControlNumber : Bool             -- b)
  requestedInstallAuthorisation : Bool   -- c) requested at the date of application
  changesInVetEstablishment : Bool       -- d) applies
  requestedChangeAuthorisation : Bool    -- d)
  envApplicable : Bool
  envCompliance : Bool                   -- e) judgment
  globalInvestment : Cents               -- f)
  concludedAtApplication : Bool          -- g)
  deriving Repr

/-- Source: DN 11/2001 [anexo] art. 5 n.º 1 (vigor 2002-05-02). Access conditions a)–g), each only when applicable; f) investment strictly above 50 000 €. -/
def meetsAccess (c : Candidate) : Bool :=
  (!c.portViabilityApplicable || c.portViabilityProven) &&
  (c.kind != .modernisation || c.hasVetControlNumber) &&
  (c.kind != .newUnitOrAdaptation || c.isArt3f || c.requestedInstallAuthorisation) &&
  (!c.changesInVetEstablishment || c.requestedChangeAuthorisation) &&
  (!c.envApplicable || c.envCompliance) &&
  decide (c.globalInvestment > 5000000) &&
  !c.concludedAtApplication

/-- Source: DN 11/2001 [anexo] art. 5 n.º 2 (vigor 2002-05-02). Approval only after the authorisations of n.º 1 c) and d) (where they apply) are presented and public-procurement compliance is shown. -/
def approvalAllowed (c : Candidate) (installAuthGranted changeAuthGranted procurementOk : Bool) : Bool :=
  meetsAccess c &&
  (c.kind != .newUnitOrAdaptation || c.isArt3f || installAuthGranted) &&
  (!c.changesInVetEstablishment || changeAuthGranted) &&
  procurementOk

/-- Exactly 50 000 € does not qualify (art. 5 n.º 1 f) "superior a"). -/
theorem fifty_thousand_exactly_fails (c : Candidate) (h : c.globalInvestment = 5000000) :
    meetsAccess c = false := by
  simp [meetsAccess, h]

/-! ## Art. 8 — sectoral evaluation; Art. 6 — selection -/

/-- Source: DN 11/2001 [anexo] art. 8 n.º 2 (vigor 1900-01-01). The base score lies between 55 and 80 points. -/
def validBase (base : Nat) : Bool := 55 ≤ base && base ≤ 80

/-- Source: DN 11/2001 [anexo] art. 8 n.º 3 (vigor 1900-01-01). Base score plus the port-area majoração, capped at 100 points. -/
def sectoralScore (base majoracao : Nat) : Nat := min 100 (base + majoracao)

/-- Source: DN 11/2001 [anexo] art. 6 n.º 1 (vigor 1900-01-01). AF = 0,4 AT + 0,6 AS, in tenths of a point. -/
def af10 (tech as : Nat) : Nat := 4 * tech + 6 * as

/-- Source: DN 11/2001 [anexo] art. 6 n.º 3 (vigor 1900-01-01). Excluded if below 50 points in either AT or AS. -/
def excluded (tech as : Nat) : Bool := tech < 50 || as < 50

/-- Regions of art. 6 n.º 5. -/
inductive Group | lisboaValeTejo | restoContinente
  deriving DecidableEq, Repr

/-- Source: DN 11/2001 [anexo] art. 6 n.os 3–5 (vigor 1900-01-01). Selected (with its ranking group) iff not excluded and economically viable or contributing to the lasting structural improvement. -/
def selection (tech as : Nat) (viable contributesLasting inLVT : Bool) : Option (Group × Nat) :=
  if !excluded tech as && (viable || contributesLasting) then
    some (if inLVT then .lisboaValeTejo else .restoContinente, af10 tech as)
  else none

/-- With a valid art. 8 base, AS is at least 55, so the AS limb of art. 6 n.º 3 never excludes. -/
theorem as_never_excluded (base maj : Nat) (h : validBase base = true) :
    50 ≤ sectoralScore base maj := by
  simp [validBase, sectoralScore] at *; omega

/-- AS never exceeds 100. -/
theorem sectoral_le_100 (base maj : Nat) : sectoralScore base maj ≤ 100 := Nat.min_le_left _ _

/-- Any non-excluded candidatura has AF ≥ 50 points. -/
theorem af_floor (tech as : Nat) (h : excluded tech as = false) : 500 ≤ af10 tech as := by
  simp [excluded, af10] at *; omega

/-! ## Arts. 9–10 — eligible expenses -/

/-- Art. 9 n.º 1 alíneas; `q` is the general-costs alínea. -/
inductive Art9Cat
  | a | b | c | d | e | f | g | h | i | j | l | m | n | o | p | q | r
  deriving DecidableEq, Repr

/-- An expense item with the facts art. 10 turns on. -/
structure Expense where
  cat : Option Art9Cat             -- none: fits no alínea of art. 9 n.º 1
  amount : Cents
  landPurchase : Bool              -- 10 a)
  leased : Bool                    -- 10 b)
  purchaseOptionPaidBeforeBalance : Bool
  provisionalUnrelatedWorks : Bool -- 10 c)
  secondHand : Bool                -- 10 d)
  tyresAsFenders : Bool
  embellishmentOrMaintenance : Bool -- 10 e)
  vehicle : Bool                   -- 10 f)
  mobileCommsOrOffice : Bool       -- 10 g)
  adminOnlyIT : Bool               -- 10 h)
  runningCost : Bool               -- 10 i)
  consumable : Bool                -- 10 j)
  amortisationYears : Nat          -- 10 l)
  dispensable : Bool               -- 10 m)
  retail : Bool                    -- 10 n)
  financialAdminOrWorkingCapital : Bool -- 10 o)
  bankGuaranteeCost : Bool         -- the 9 q) exception to 10 o)
  undocumented : Bool              -- 10 p)
  recoverableVAT : Bool            -- 10 q)
  incurred : Date                  -- 10 r)
  paid : Date
  deriving Repr

/-- Source: DN 11/2001 [anexo] art. 10 r) (vigor 2003-02-19). Cut-off date: 22 December 1999. -/
def cutoff : Date := ⟨1999, 12, 22⟩

/-- Source: DN 11/2001 [anexo] art. 10 (vigor 2003-02-19). Ineligibility grounds a)–r) with their exceptions (b: purchase option exercised and paid; d: tyres used as fenders; o: 9 q) guarantee costs). -/
def ineligible (x : Expense) : Bool :=
  x.landPurchase ||
  (x.leased && !x.purchaseOptionPaidBeforeBalance) ||
  x.provisionalUnrelatedWorks ||
  (x.secondHand && !x.tyresAsFenders) ||
  x.embellishmentOrMaintenance || x.vehicle || x.mobileCommsOrOffice || x.adminOnlyIT ||
  x.runningCost || x.consumable ||
  decide (x.amortisationYears ≤ 1) ||
  x.dispensable || x.retail ||
  (x.financialAdminOrWorkingCapital && !(x.cat == some .q && x.bankGuaranteeCost)) ||
  x.undocumented || x.recoverableVAT ||
  (decide (x.incurred < cutoff) && decide (x.paid < cutoff))

/-- Source: DN 11/2001 [anexo] art. 9 n.º 1 (vigor 2003-02-19). An item is eligible if it falls under some alínea and no ground of art. 10 applies. -/
def itemEligible (x : Expense) : Bool := x.cat.isSome && !ineligible x

/-- Sum of eligible items outside alínea q). -/
def otherEligible (xs : List Expense) : Cents :=
  (xs.filter (fun x => itemEligible x && x.cat != some .q)).foldl (fun s x => s + x.amount) 0

/-- Sum of eligible items under alínea q). -/
def generalCostsClaimed (xs : List Expense) : Cents :=
  (xs.filter (fun x => itemEligible x && x.cat == some .q)).foldl (fun s x => s + x.amount) 0

/-- Source: DN 11/2001 [anexo] art. 9 n.º 1 q) e n.º 2 (vigor 2003-02-19). General costs count up to 12 % of the other eligible expenses; result in units of 1/100 cent. -/
def generalCostsAllowed100 (others general : Cents) : Int := min (100 * general) (12 * others)

/-- Source: DN 11/2001 [anexo] art. 9 n.º 1 e n.º 2 (vigor 2003-02-19). Total eligible expenses (units of 1/100 cent). -/
def eligibleTotal100 (xs : List Expense) : Int :=
  100 * otherEligible xs + generalCostsAllowed100 (otherEligible xs) (generalCostsClaimed xs)

/-- The 12 % cap of art. 9 q) is 12/112 of the eligible total, not 12 % of it. -/
theorem general_costs_share_of_total (o g : Int) :
    112 * generalCostsAllowed100 o g ≤ 12 * (100 * o + generalCostsAllowed100 o g) := by
  unfold generalCostsAllowed100; omega

/-! ## Art. 11 — support rate -/

/-- Source: DN 11/2001 [anexo] art. 11 n.º 1 e n.º 2 (vigor 1900-01-01). Non-repayable grant: IFOP up to 75 % of eligible investment, rest borne by the promoter; for collective-interest projects of producer organisations / shipowner or fishermen associations the promoter share may be reduced to `reducedPromoterPct` (fixed by despacho). Checks a proposed public share. -/
def supportOk (eligible ifop otherPublic : Cents) (collectiveByOrg : Bool) (reducedPromoterPct : Nat) : Bool :=
  decide (0 ≤ ifop) && decide (0 ≤ otherPublic) &&
  decide (100 * ifop ≤ 75 * eligible) &&
  (if collectiveByOrg then
     decide (100 * (eligible - ifop - otherPublic) ≥ (reducedPromoterPct : Int) * eligible)
   else decide (otherPublic = 0))

/-- Outside n.º 2 the promoter bears at least 25 %. -/
theorem promoter_at_least_25 (e i o : Cents) (r : Nat) (h : supportOk e i o false r = true) :
    100 * (e - i - o) ≥ 25 * e := by
  simp only [supportOk, Bool.and_eq_true, decide_eq_true_eq, Bool.false_eq_true, if_false] at h
  obtain ⟨⟨⟨_, _⟩, h75⟩, h0⟩ := h
  subst h0; simp only [Cents] at *; omega

/-! ## Art. 12 — applications -/

/-- `o` happened on or before day `last`. -/
def within (o : Option Nat) (last : Nat) : Bool :=
  match o with
  | some x => decide (x ≤ last)
  | none => false

/-- Outcome of a request for clarification. -/
inductive ReplyOutcome | answered | excused | withdrawn
  deriving DecidableEq, Repr

/-- Source: DN 11/2001 [anexo] art. 12 n.º 3 (vigor 1900-01-01). Reply period: 15 days unless another is fixed. -/
def replyPeriod (fixed : Option Nat) : Nat := fixed.getD 15

/-- Source: DN 11/2001 [anexo] art. 12 n.os 3–4 (vigor 1900-01-01). No reply within the period is a withdrawal, unless non-imputability is shown within that same period. Days are `Date.toDays` numbers. -/
def replyOutcome (request : Nat) (fixed : Option Nat) (reply excuse : Option Nat) : ReplyOutcome :=
  let last := request + replyPeriod fixed
  if within reply last then .answered
  else if within excuse last then .excused
  else .withdrawn

/-- Source: DN 11/2001 [anexo] art. 12 n.º 5 (vigor 1900-01-01). Applications close on 30 June 2006, or an earlier date set by the gestor. -/
def closingDate (gestorDate : Option Date) : Date :=
  match gestorDate with
  | some d => if d < ⟨2006, 6, 30⟩ then d else ⟨2006, 6, 30⟩
  | none => ⟨2006, 6, 30⟩

/-- Art. 12 n.º 4: an excuse given one day after the reply period is too late. -/
theorem art12_excuse_window_inside (req : Nat) (f : Option Nat) :
    replyOutcome req f none (some (req + replyPeriod f + 1)) = .withdrawn := by
  simp [replyOutcome, within]

/-! ## Art. 13 — decision deadline -/

/-- Source: DN 11/2001 [anexo] art. 13 n.º 4 (vigor 2003-02-19). Decision within 90 days of presentation, only once the file is complete; each request for clarification interrupts the period, which restarts in full from `restart` (the last request, in our reading). Days are `Date.toDays` numbers. -/
def decisionDeadline (presented : Nat) (complete : Bool) (restart : Option Nat) : Option Nat :=
  if !complete then none else some (max presented (restart.getD presented) + 90)

/-- Interruption has no cap: a request on the last day pushes the deadline to 179 days. -/
theorem interruption_extends (p : Nat) :
    decisionDeadline p true (some (p + 89)) = some (p + 179) := by
  simp [decisionDeadline]

/-! ## Art. 14 — award and payment -/

/-- Source: DN 11/2001 [anexo] art. 14 n.os 1–2 (vigor 2003-02-19). Contract/protocol within 30 days of receiving the award; otherwise the right is lost unless non-imputability is proven within the following 15 days. Days are `Date.toDays` numbers. -/
def rightKept (receipt : Nat) (signed excuse : Option Nat) : Bool :=
  within signed (receipt + 30) || within excuse (receipt + 30 + 15)

/-- Source: DN 11/2001 [anexo] art. 14 n.os 3–6 (vigor 2003-02-19). An instalment may be paid if the promoter's tax and social-security situation is regular, proof of payment is given, (first instalment) 25 % of the year-1 eligible investment is realised, the cumulative payment stays proportional to the realised eligible investment, and (last instalment, no advances) it is at least 10 % of the support. -/
def instalmentOk (taxSSRegular proofs isFirst isLast advancesGranted : Bool)
    (year1Planned year1Realised eligible realised support paidBefore instalment : Cents) : Bool :=
  taxSSRegular && proofs &&
  (!isFirst || decide (100 * year1Realised ≥ 25 * year1Planned)) &&
  decide ((paidBefore + instalment) * eligible ≤ support * realised) &&
  (!isLast || advancesGranted || decide (100 * instalment ≥ 10 * support))

/-- Source: DN 11/2001 [anexo] art. 14 n.º 7 (vigor 2003-02-19). Advances may be granted; for a private promoter only against a guarantee in favour of IFADAP. -/
def advanceOk (privatePromoter guaranteeGiven : Bool) : Bool := !privatePromoter || guaranteeGiven

/-- If the whole support is paid and the last instalment met the 10 % floor, the earlier instalments total at most 90 %. -/
theorem nonfinal_paid_le_90 (paidBefore last support : Cents)
    (htot : paidBefore + last = support) (h10 : 100 * last ≥ 10 * support) :
    100 * paidBefore ≤ 90 * support := by
  simp only [Cents] at *; omega

/-- Art. 14 n.º 2 gives a 15-day excuse window after the 30-day signing period (contrast art. 12 n.º 4). -/
theorem art14_excuse_window_after (r : Nat) :
    rightKept r none (some (r + 45)) = true ∧ rightKept r none (some (r + 46)) = false := by
  simp [rightKept, within]

/-! ## Art. 15 — promoter obligations with deadlines -/

/-- Adds `k` years (same day/month; 29 Feb to 28 Feb in a non-leap year). Modelling choice. -/
def addYears (t : Date) (k : Nat) : Date :=
  if t.m = 2 ∧ t.d = 29 ∧ Date.isLeap (t.y + k) = false then ⟨t.y + k, 2, 28⟩ else ⟨t.y + k, t.m, t.d⟩

/-- Source: DN 11/2001 [anexo] art. 15 c) (vigor 1900-01-01). Start within 180 days and complete within two years of signing the contract/protocol. -/
def executionTimely (contract start completion : Date) : Bool :=
  decide (start.toDays ≤ (contract.addDays 180).toDays) && decide (completion ≤ addYears contract 2)

/-- Source: DN 11/2001 [anexo] art. 15 g) (vigor 1900-01-01). Insurance of at least the support amount, for 10 years (buildings/installations) or 6 years (equipment) after the end of works; returns the required end date. -/
def insuranceUntil (isBuilding : Bool) (endOfWorks : Date) : Date :=
  addYears endOfWorks (if isBuilding then 10 else 6)

/-- Source: DN 11/2001 [anexo] art. 15 g) (vigor 1900-01-01). Insured amount must be at least the support granted. -/
def insuranceAmountOk (insured support : Cents) : Bool := decide (insured ≥ support)

/-- Source: DN 11/2001 [anexo] art. 15 i) (vigor 1900-01-01). Disposal without the gestor's prior authorisation is barred for 6 years from acquisition (equipment) or 10 years from the end of works (installations). -/
def disposalBarred (isInstallation : Bool) (acquisition endOfWorks disposal : Date) (authorised : Bool) : Bool :=
  !authorised &&
  (if isInstallation then decide (disposal < addYears endOfWorks 10)
   else decide (disposal < addYears acquisition 6))

/-- Source: DN 11/2001 [anexo] art. 15 j) (vigor 1900-01-01). Final report to IFADAP within one year of the material conclusion of the investment. -/
def reportTimely (conclusion report : Date) : Bool := decide (report ≤ addYears conclusion 1)

end Law.Acts.DN_11_2001.P007
