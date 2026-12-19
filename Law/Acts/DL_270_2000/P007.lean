import Law.Common

/-!
# DL 270/2000 (sale of the housing of the Serviços Sociais da GNR), articles 6-11, 14, 15

## Articles formalized
* 6 (ónus e direito de preferência): seven-year burden (permanent residence only, no lease, no alienation except a
  sale in judicial execution), extinguished by lapse of the period or the death of the acquirer; 30-year SSGNR
  preference at the first-sale price updated by an inflation index; nullity of contrary deals (n.º 5).
* 7 (venda de imóvel arrendado): who may buy a leased unit (tenant resident for more than five years or, on the
  tenant's death, the persons of a)-e) with their conditions) and the priority of n.º 2 (order of the alíneas, then
  nearest kin, then oldest).
* 8 (preço de venda): V = Cf x Cc x Au x Pc x (1 - 0,85 x Vt), the Cf increments of n.º 4, rounding up to the
  thousand escudos, and the land value of moradias (n.º 8).
* 9 (proposta de venda): 60-day acceptance period, notification form, required content of the proposal.
* 10 (reclamação do preço): admissibility of the claim, the 30-day answer of the SSGNR, silence or wrong form as
  acceptance of the claimant's price (n.º 4), and the 30-day period of n.º 5.
* 11 (contrato): 90-day period, notice at least 15 days ahead, full payment at the act, buyer's declaration.
* 14 (imóvel devoluto): only to a SSGNR beneficiary, sealed-bid tender, floor price from art. 8; contract within 60
  days with 15 days' notice; remainder paid at the act.
* 15 (terrenos do Estado): amounts due paid within one year of the communication of the valuation.

## Modelling choices and readings
* Periods in days are day numbers (`Date.toDays` or any day count); the statute does not fix a counting regime, so
  they are added continuously. Periods in years use `addYears` (same month/day, compared by `Date.key`; a 29 Feb start
  thus ends on 28 Feb of a common year inclusive).
* Art. 6: the residence-only use is read as part of the n.º 1 burden and so extinguished with it (n.º 2). The
  preference (n.º 3) is read as running from the SSGNR sale ("primeira alienação", whose price is the one "constante
  do título de aquisição"), as applying to voluntary alienations only ("pretenda alienar"), and as NOT extinguished by
  the acquirer's death (n.º 2 speaks only of "o prazo previsto no n.º 1"). The inflation index is a parameter; the
  statute gives no rounding, so the updated price is floored.
* Art. 7: the five-year residence is read as a condition of the living tenant only; on death the successors' own
  conditions of a)-e) apply. Cohabitation is measured at the tenant's death ("convivesse"). Kinship degree and birth
  date are inputs; spouse separation (judicial or de facto) is a `Bool`.
* Art. 8: Cf, Cc and Vt are in thousandths, Au in hundredths of m², Pc in escudos per m², all money in escudos (the
  DB text still says escudos). Cc (n.º 5, another regime), Pc (n.º 6, yearly diploma), Vt (n.º 7, annex table, which
  the DB gives only as "ver tabela no documento original") and the land value (n.º 8) are parameters. N.º 3 fixes the
  base of Cf at 1 only for units meeting the RGEU habitability conditions; no other base is given, so it is a
  parameter. The land value is read as added to V before the rounding. "Milhar de escudos imediatamente superior" is
  read as a ceiling; `rounding_readings_differ` shows that the strict reading (always to the next thousand) differs
  exactly on exact multiples of 1 000.
* Art. 10: the response deadline runs from the SSGNR's receipt of the claim; a response that is late or not by
  registered letter with AR yields the claimant's price (n.º 4). On a valid response the price to be accepted or
  refused under n.º 5 is the SSGNR's.
* Art. 11: the 90 days run from the later of acceptance and price fixing.

## Findings
None.

## Notes
* Art. 7 e) gives the de facto partner a right only if the tenant "não seja casado ou esteja separado judicialmente",
  while a) excludes a spouse separated "de facto": for a married tenant separated only de facto, neither the spouse
  nor the partner qualifies (`deFacto_separation_gap`). A policy choice modelled on the lease-succession rules, not
  treated as a finding.
* Art. 10 n.º 4 fixes the claimant's own price on SSGNR silence, whatever that price is (`late_answer_fixes_claim`).
* Art. 10 n.º 5 gives no consequence for the buyer's silence after the SSGNR answer; only the silence on the initial
  proposal is regulated (art. 12, not in this batch). Left as an input.
* Art. 14 n.º 2 does not require registered letter or personal notice, unlike art. 11 n.º 1; modelled as stated.
* `latest_notice_art11` / `latest_notice_art14`: notice must go out by day 75 / day 45 of the respective period.

## Left out
Art. 11 n.º 1 form of the contract (escritura or documento particular autenticado) and 6 n.º 4 (registration of
the burdens) are recorded as `Bool` conditions; the tender regulation of art. 14 n.º 1 (portaria) and the valuation
procedure of art. 15 n.º 1 are outside the text.
-/

namespace Law.Acts.DL_270_2000.P007

open Law

/-- Same calendar day `n` years later (no normalisation; compared through `Date.key`). -/
def addYears (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

/-! ## Article 6 -/

/-- Kinds of act on the sold unit relevant to art. 6. -/
inductive Act6 | lease | voluntaryAlienation | judicialExecutionSale
  deriving DecidableEq, Repr

/-- Source: DL 270/2000 [decreto] art. 6 n.º 1 (vigor 2008-07-21). The burden (residence only, no lease, no
alienation) runs for the seven years after the purchase; n.º 2: it ends at the end of that period or on the death of
the acquirer. -/
def burdenActive (purchase now : Date) (acquirerAlive : Bool) : Bool :=
  acquirerAlive && decide (now < addYears purchase 7)

/-- Source: DL 270/2000 [decreto] art. 6 n.º 1 (vigor 2008-07-21). A lease or alienation is barred while the burden
is active, except a sale in judicial execution. -/
def act6PermittedByBurden (a : Act6) (purchase now : Date) (acquirerAlive : Bool) : Bool :=
  a == .judicialExecutionSale || !burdenActive purchase now acquirerAlive

/-- Source: DL 270/2000 [decreto] art. 6 n.º 1 (vigor 2008-07-21). While the burden is active the unit must be used
exclusively as permanent residence of the acquirer and household. -/
def useCompliant (purchase now : Date) (acquirerAlive permanentResidenceOfHousehold : Bool) : Bool :=
  !burdenActive purchase now acquirerAlive || permanentResidenceOfHousehold

/-- Source: DL 270/2000 [decreto] art. 6 n.º 3 (vigor 2008-07-21). The SSGNR preference lasts 30 years from the
first alienation (the SSGNR sale) and covers alienations the acquirer intends to make. -/
def preferenceApplies (a : Act6) (firstAlienation now : Date) : Bool :=
  a == .voluntaryAlienation && decide (now < addYears firstAlienation 30)

/-- Source: DL 270/2000 [decreto] art. 6 n.º 3 (vigor 2008-07-21). Preference price: the price of the first
alienation in the title, updated by the inflation index (ratio `idxNow / idxBase`, floored). -/
def preferencePrice (firstPrice idxBase idxNow : Nat) : Nat := firstPrice * idxNow / idxBase

/-- Source: DL 270/2000 [decreto] art. 6 n.º 5 (vigor 2008-07-21). A deal is valid only if it respects the burden of
n.º 1-2, the use obligation and, where the preference applies, the SSGNR were offered it and did not exercise it;
n.º 4: the burdens must appear in the sale contract and be registered (checked on the SSGNR sale). Otherwise null. -/
def dealValid (a : Act6) (purchase now : Date) (acquirerAlive preferenceOfferedAndNotExercised : Bool) : Bool :=
  act6PermittedByBurden a purchase now acquirerAlive &&
    (!preferenceApplies a purchase now || preferenceOfferedAndNotExercised)

/-- Source: DL 270/2000 [decreto] art. 6 n.º 4 (vigor 2008-07-21). The SSGNR sale contract must state the burdens,
which are subject to registration. -/
def saleContractCarriesBurdens (statedInContract registered : Bool) : Bool := statedInContract && registered

/-- A sale in judicial execution is never barred by the n.º 1 burden, nor caught by the preference. -/
theorem judicial_sale_always_valid (p n : Date) (alive b : Bool) :
    dealValid .judicialExecutionSale p n alive b = true := by
  simp [dealValid, act6PermittedByBurden, preferenceApplies]

/-- After the acquirer's death the heirs may sell at once (no seven-year bar), yet within 30 years the SSGNR
preference still has to be offered: a sale without it is null. -/
theorem heirs_free_but_preference_binds (p n : Date) (h : n < addYears p 30) :
    act6PermittedByBurden .voluntaryAlienation p n false = true ∧
    dealValid .voluntaryAlienation p n false false = false := by
  simp [dealValid, act6PermittedByBurden, burdenActive, preferenceApplies, h]

/-- Inside the seven years a living acquirer cannot lease, even with the SSGNR's agreement. -/
theorem no_lease_in_seven_years (p n : Date) (h : n < addYears p 7) (b : Bool) :
    dealValid .lease p n true b = false := by
  simp [dealValid, act6PermittedByBurden, burdenActive, h]

/-! ## Article 7 -/

/-- The persons of art. 7 n.º 1 a)-e), in the order of the alíneas. -/
inductive Successor | spouse | descendant | ascendant | affineStraight | partner
  deriving DecidableEq, Repr

/-- Rank of a successor class (alínea order, n.º 2). -/
def Successor.rank : Successor → Nat
  | .spouse => 0 | .descendant => 1 | .ascendant => 2 | .affineStraight => 3 | .partner => 4

/-- Source: DL 270/2000 [decreto] art. 7 n.º 1 (vigor 1900-01-01). A living tenant may buy only if resident for
more than five years. -/
def tenantMayBuy (residenceStart now : Date) : Bool := decide (addYears residenceStart 5 < now)

/-- Facts on a would-be successor of a deceased tenant. -/
structure Candidate where
  kind : Successor
  /-- spouse separated judicially of persons and goods, or de facto -/
  separated : Bool
  /-- start of cohabitation with the tenant (b-e) -/
  cohabStart : Date
  /-- degree of kinship or affinity (n.º 2 tie-break) -/
  degree : Nat
  birth : Date
  deriving Repr

/-- Source: DL 270/2000 [decreto] art. 7 n.º 1 a)-e) (vigor 1900-01-01). Whether a candidate qualifies at the
tenant's death: a) spouse not separated; b)-d) cohabitation of more than one year; e) life in conditions analogous
to spouses for more than two years, only if the tenant was unmarried or judicially separated. -/
def candidateQualifies (c : Candidate) (death : Date) (tenantMarried tenantJudiciallySeparated : Bool) : Bool :=
  match c.kind with
  | .spouse => !c.separated
  | .descendant | .ascendant | .affineStraight => decide (addYears c.cohabStart 1 < death)
  | .partner => decide (addYears c.cohabStart 2 < death) && (!tenantMarried || tenantJudiciallySeparated)

/-- Source: DL 270/2000 [decreto] art. 7 n.º 2 (vigor 1900-01-01). `a` takes precedence over `b`: earlier alínea;
within the same alínea, the nearer degree; then the older person. -/
def precedes (a b : Candidate) : Bool :=
  a.kind.rank < b.kind.rank ||
    (a.kind.rank == b.kind.rank &&
      (a.degree < b.degree || (a.degree == b.degree && decide (a.birth < b.birth))))

/-- A qualifying spouse precedes every other class. -/
theorem spouse_first (a b : Candidate) (ha : a.kind = .spouse) (hb : b.kind ≠ .spouse) :
    precedes a b = true := by
  cases hk : b.kind <;> simp_all [precedes, Successor.rank]

/-- The priority never runs both ways. -/
theorem precedes_asymm (a b : Candidate) (h : precedes a b = true) : precedes b a = false := by
  have hlt : ∀ x y : Date, (x < y) ↔ x.key < y.key := fun _ _ => Iff.rfl
  apply Bool.eq_false_iff.mpr
  intro h2
  simp only [precedes, Bool.or_eq_true, Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq, hlt] at h h2
  omega

/-- Gap between a) and e): a married tenant separated only de facto leaves neither the (separated) spouse nor the de
facto partner qualified. -/
theorem deFacto_separation_gap (s p : Candidate) (death : Date)
    (hs : s.kind = .spouse) (hsep : s.separated = true) (hp : p.kind = .partner) :
    candidateQualifies s death true false = false ∧ candidateQualifies p death true false = false := by
  simp [candidateQualifies, hs, hp, hsep]

/-! ## Article 8 -/

/-- Garage, yard or attic/basement: none, private (individual) or collective. -/
inductive Annex | none | priv | coll
  deriving DecidableEq, Repr

/-- Source: DL 270/2000 [decreto] art. 8 n.º 3-4 (vigor 1900-01-01). Comfort factor Cf in thousandths: base 1 for
RGEU-habitable units (otherwise `baseOther`, not fixed by the statute), plus 0,1 / 0,07 for an individual /
collective garage, 0,08 / 0,06 for a private / collective yard of at least 30 m² (share per unit), 0,08 / 0,06 for a
private / collective attic or basement usable as storage of at least 8 m². Areas in m². -/
def cf (habitable : Bool) (baseOther : Nat) (garage yard attic : Annex) (yardArea atticArea : Nat) : Nat :=
  (if habitable then 1000 else baseOther)
  + (match garage with | .priv => 100 | .coll => 70 | .none => 0)
  + (if 30 ≤ yardArea then (match yard with | .priv => 80 | .coll => 60 | .none => 0) else 0)
  + (if 8 ≤ atticArea then (match attic with | .priv => 80 | .coll => 60 | .none => 0) else 0)

/-- Source: DL 270/2000 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Depreciation factor (1 - 0,85 x Vt) in
millionths, Vt in thousandths (Vt from the annex table, a parameter). -/
def depFactor (vt : Nat) : Nat := 1000000 - 850 * vt

/-- Source: DL 270/2000 [decreto] art. 8 n.º 2 (vigor 1900-01-01). V = Cf x Cc x Au x Pc x (1 - 0,85 x Vt), as an
exact numerator over `10^14` escudos (Cf, Cc in thousandths, Au in hundredths of m², Pc escudos/m²). -/
def valueNum (cf cc au pc vt : Nat) : Nat := cf * cc * au * pc * depFactor vt

/-- Denominator of `valueNum`. -/
def valueDen : Nat := 100000000000000

/-- Source: DL 270/2000 [decreto] art. 8 n.º 1 and n.º 8 (vigor 1900-01-01). Sale price in escudos: V (plus the land
value for moradias unifamiliares, in escudos) rounded up to the thousand escudos. -/
def salePrice (cf cc au pc vt land : Nat) : Nat :=
  (valueNum cf cc au pc vt + land * valueDen + valueDen * 1000 - 1) / (valueDen * 1000) * 1000

/-- Cf lies between its base and base + 0,26. -/
theorem cf_bounds (h : Bool) (b : Nat) (g y a : Annex) (ya aa : Nat) :
    (if h then 1000 else b) ≤ cf h b g y a ya aa ∧ cf h b g y a ya aa ≤ (if h then 1000 else b) + 260 := by
  unfold cf
  cases g <;> cases y <;> cases a <;> by_cases h1 : 30 ≤ ya <;> by_cases h2 : 8 ≤ aa <;> simp [h1, h2] <;> omega

/-- With Vt ≤ 1 the depreciation never removes more than 85 % of the value. -/
theorem dep_floor (vt : Nat) (h : vt ≤ 1000) : 150000 ≤ depFactor vt := by
  unfold depFactor; omega

/-- Older units are never dearer: depreciation is antitone in Vt. -/
theorem dep_antitone (v w : Nat) (h : v ≤ w) : depFactor w ≤ depFactor v := by
  unfold depFactor; omega

/-- Rounding is upwards and by less than 1 000 escudos. -/
theorem salePrice_bounds (cf cc au pc vt land : Nat) :
    valueNum cf cc au pc vt + land * valueDen ≤ salePrice cf cc au pc vt land * valueDen ∧
    salePrice cf cc au pc vt land * valueDen < valueNum cf cc au pc vt + land * valueDen + 1000 * valueDen := by
  unfold salePrice valueDen
  generalize valueNum cf cc au pc vt + land * 100000000000000 = x
  constructor <;> omega

/-- Ceiling reading of "milhar imediatamente superior" (used). -/
def roundCeil (v : Nat) : Nat := (v + 999) / 1000 * 1000
/-- Strict reading: always the next thousand above. -/
def roundStrict (v : Nat) : Nat := (v / 1000 + 1) * 1000

/-- The two readings of n.º 1 differ exactly when V is already a whole number of thousands. -/
theorem rounding_readings_differ (v : Nat) : roundCeil v ≠ roundStrict v ↔ v % 1000 = 0 := by
  unfold roundCeil roundStrict; omega

/-! ## Article 9 -/

/-- Ways of notifying or communicating used in arts. 9-11. -/
inductive Notice | personal | registeredAR | other
  deriving DecidableEq, Repr

/-- Source: DL 270/2000 [decreto] art. 9 n.º 1 (vigor 1900-01-01). The proposal is notified personally or by
registered letter with AR, and is valid only if it contains all essential elements and all price criteria of
art. 8 (n.º 2). -/
def proposalValid (n : Notice) (hasEssentials hasPriceCriteria : Bool) : Bool :=
  (n == .personal || n == .registeredAR) && hasEssentials && hasPriceCriteria

/-- Source: DL 270/2000 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Last day to declare acceptance in writing: 60
days from notification. -/
def acceptanceDeadline (notifDay : Nat) : Nat := notifDay + 60

/-- Source: DL 270/2000 [decreto] art. 9 n.º 1 (vigor 1900-01-01). A written acceptance is timely if made within the
60 days. -/
def acceptanceTimely (notifDay declDay : Nat) (written : Bool) : Bool :=
  written && decide (declDay ≤ acceptanceDeadline notifDay)

/-! ## Article 10 -/

/-- Source: DL 270/2000 [decreto] art. 10 n.º 1-2 (vigor 1900-01-01). A price claim is admissible if based on an
error of fact or law, reasoned (with documents where relevant), sent by registered letter with AR within the 60 days
of art. 9 n.º 1, and states the price considered correct. -/
def claimAdmissible (notifDay filedDay : Nat) (n : Notice) (errorOfFactOrLaw reasoned docsIfNeeded statesPrice : Bool) :
    Bool :=
  errorOfFactOrLaw && reasoned && docsIfNeeded && statesPrice && n == .registeredAR &&
    decide (filedDay ≤ acceptanceDeadline notifDay)

/-- The SSGNR answer: day sent, form, price indicated. -/
structure Answer where
  day : Nat
  form : Notice
  price : Nat

/-- Source: DL 270/2000 [decreto] art. 10 n.º 3-4 (vigor 1900-01-01). Price resulting from an admissible claim: the
SSGNR price if they answered by registered letter with AR within 30 days of receiving the claim; otherwise (silence,
late or wrong form) the claimant's price is deemed accepted. -/
def priceAfterClaim (receiptDay claimedPrice : Nat) (ans : Option Answer) : Nat :=
  match ans with
  | some a => if a.form == .registeredAR && decide (a.day ≤ receiptDay + 30) then a.price else claimedPrice
  | none => claimedPrice

/-- Source: DL 270/2000 [decreto] art. 10 n.º 5 (vigor 1900-01-01). Last day for the claimant to declare, by
registered letter with AR, whether the SSGNR price is accepted: 30 days from receipt of the answer. -/
def finalDeclarationDeadline (answerReceiptDay : Nat) : Nat := answerReceiptDay + 30

/-- A late answer, even by one day, fixes the claimant's own price, whatever it is. -/
theorem late_answer_fixes_claim (r c : Nat) (a : Answer) (h : r + 30 < a.day) :
    priceAfterClaim r c (some a) = c := by
  simp [priceAfterClaim]; intro _; omega

/-! ## Article 11 -/

/-- Source: DL 270/2000 [decreto] art. 11 n.º 1 (vigor 2008-07-21). The contract (escritura or documento particular
autenticado) is held within 90 days of acceptance and price fixing (the later), on a date set by the SSGNR who notify
the buyer personally or by registered letter with AR at least 15 days ahead. -/
def contractScheduleValid (acceptDay priceFixedDay noticeDay contractDay : Nat) (n : Notice) (properForm : Bool) :
    Bool :=
  properForm && (n == .personal || n == .registeredAR) &&
    decide (contractDay ≤ max acceptDay priceFixedDay + 90) && decide (noticeDay + 15 ≤ contractDay)

/-- Source: DL 270/2000 [decreto] art. 11 n.º 2-3 (vigor 2008-07-21). At the act the price is fully paid (counting
any earlier payment by the buyer) and the buyer hands over the declaration accepting the unit as it is. -/
def contractActCompliant (price paidBefore paidAtAct : Nat) (asIsDeclaration : Bool) : Bool :=
  decide (paidBefore + paidAtAct = price) && asIsDeclaration

/-- The SSGNR must send the notice no later than day 75 of the 90-day period. -/
theorem latest_notice_art11 (a p nd cd : Nat) (n : Notice) (f : Bool)
    (h : contractScheduleValid a p nd cd n f = true) : nd ≤ max a p + 75 := by
  simp [contractScheduleValid] at h; omega

/-! ## Article 14 -/

/-- Source: DL 270/2000 [decreto] art. 14 n.º 1 (vigor 2008-07-21). A vacant unit may be sold only to a SSGNR
beneficiary, through a sealed-bid tender, at no less than the art. 8 price. -/
def vacantSaleAllowed (buyerIsBeneficiary sealedBidTender : Bool) (bid art8Price : Nat) : Bool :=
  buyerIsBeneficiary && sealedBidTender && decide (art8Price ≤ bid)

/-- Source: DL 270/2000 [decreto] art. 14 n.º 2 (vigor 2008-07-21). Contract within 60 days of the winning bid,
date set by the SSGNR with at least 15 days' notice to the buyer. -/
def vacantScheduleValid (winDay noticeDay contractDay : Nat) (properForm : Bool) : Bool :=
  properForm && decide (contractDay ≤ winDay + 60) && decide (noticeDay + 15 ≤ contractDay)

/-- Source: DL 270/2000 [decreto] art. 14 n.º 3 (vigor 2008-07-21). The remainder of the price is fully paid at the
act unless paid earlier by the buyer. -/
def vacantPaymentCompliant (price paidBefore paidAtAct : Nat) : Bool := decide (paidBefore + paidAtAct = price)

/-- The notice for a vacant-unit sale must go out by day 45 after the winning bid. -/
theorem latest_notice_art14 (w nd cd : Nat) (f : Bool) (h : vacantScheduleValid w nd cd f = true) :
    nd ≤ w + 45 := by
  simp [vacantScheduleValid] at h; omega

/-! ## Article 15 -/

/-- Source: DL 270/2000 [decreto] art. 15 n.º 1-2 (vigor 1900-01-01). For buildings on private State land the SSGNR
pay the price set by the State-property valuation; payment is timely if made in full within one year of the
communication of the valuation. -/
def landPaymentTimely (communication payment : Date) (valuation paid : Nat) : Bool :=
  decide (paid = valuation) && decide (payment ≤ addYears communication 1)

end Law.Acts.DL_270_2000.P007
