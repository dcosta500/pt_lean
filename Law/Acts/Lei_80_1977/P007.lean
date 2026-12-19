import Law.Common

/-!
# Lei 80/1977 (indemnizações por nacionalizações e expropriações) — batch 007: arts. 3, 5, 7, 9, 10, 17, 20, 26, 37

Formalized (all nine articles; nothing is triaged):
* art. 3: the four exclusions from the regime (n.º 1 a)–d)), the suspension of liquidation and the loss of the right on
  a final conviction (n.º 2), the restoration of the right if no judicial process is instituted within one year of the
  law's entry into force (n.º 3), and the bankruptcy case (n.º 4: no provisional liquidation, definitive liquidation
  only if bankruptcy is later declared and the estate's liquidation yields an indemnity).
* art. 5: the 30-day deadline for the credit institutions to send the declarations to the Junta do Crédito Público,
  counted from the end of the filing period of art. 4 n.º 3; the spouses' rule as an input.
* art. 7: unjustified late filing puts the holder in class XII; the deciding minister(s); the 60-day extension for
  migrant workers and their families resident abroad.
* art. 9: the 60-day deadline for the Minister of Finance's provisional-value despacho and the 30-day deadline for the
  Junta to compute each holder's provisional indemnity.
* art. 10: the 60/90-day deadline for the joint despacho on agrarian-reform indemnities and the 30-day communication.
* art. 17: the 30-day communication of definitive values, with the holders' identification in the art. 15 case.
* art. 20: n.º 2 preference for cash payments up to 50000$00 (n.º 1 is the authorisation to legislate, encoded only as
  the scope of n.º 2: class I indemnities and those for pending fruits).
* art. 26: the 100-million-conto ceiling of the loan and supplementary issues authorised by the Assembleia.
* art. 37: the 60-day deadline for the Government's decree-law.

Modelling choices and readings:
* Money in centavos (`Cents`): 50000$00 = 5 000 000; one conto = 1000$00, so 100 milhões de contos = 10¹³ centavos.
* The law's entry into force is not in the DB text (no vigor article); it is a parameter `entry`. "A contar da
  presente lei" (arts. 9 n.º 1, 37) is read as counted from that same date.
* "Dentro de / nos k dias seguintes a X" is read as: on or after X and at most k calendar days after X
  (`withinDays`, via `Date.toDays`). "Um ano" (art. 3 n.º 3) is 365 or 366 days and is given as the end date `yearEnd`.
* The filing periods of arts. 4 and 6 are fixed by portaria (outside the DB): the end date is an input.
* art. 3: judgments ("indícios", "seguros indícios", "abandono injustificado", the CPC art. 1147 grounds) are Bool
  inputs. n.º 3 is read as covering any judicial process for the a)/b) liabilities instituted up to the end of the year,
  including one already pending; read literally ("não for instaurado ... no prazo de um ano") a process instituted
  before entry into force would not count. The text says nothing on an acquittal; it is read as lifting the suspension.
  The conviction deprives of the right when it is final and states that effect ("devendo tal efeito constar").
* art. 3 n.º 1 c) excludes the person from the regime but n.º 4 allows definitive liquidation; n.º 4 is read as the
  special rule for c).
* art. 10 n.º 1: "no caso de esta já ter tido lugar à data da publicação do decreto-lei" is read with ≤ (an
  expropriation published on the same day as the decree-law takes the 90-day rule).
* art. 20 n.º 2: the upper limit of class III is in the annex table, which the DB does not carry ("ver documento
  original"); it is a parameter. Likewise class XII's conditions (art. 7 n.º 1) are referred to only by name.

Notes (not findings):
* art. 3 n.º 1 b) says "dos actos previstos no artigo anterior"; art. 2 states only that indemnities are allocated in
  two phases and has no acts. n.º 2 ("co-autoria ... cumplicidade ou encobrimento de tais actos") shows the acts meant
  are those of alínea a); encoded so.
* art. 9 n.º 2 tells the Junta to take into account "os elementos referidos no n.º 2 do artigo 10.º", which concern
  agrarian-reform holders; the per-holder share data are those of art. 5 n.º 2. The duty and its deadline are unaffected.
* `art10_later_expropriation_earlier_deadline`: an expropriation published the day after the decree-law has an earlier
  deadline than one published the day before (61 vs 90 days after the decree-law). By design, not an error.

Findings: none.
-/

namespace Law.Acts.Lei_80_1977.P007

open Law

theorem le_iff (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl

/-- `act` happens on or after `start` and at most `k` days after it. -/
def withinDays (start act : Date) (k : Nat) : Bool :=
  decide (start.toDays ≤ act.toDays ∧ act.toDays ≤ start.toDays + k)

/-! ## Art. 3 — Exclusions -/

/-- Facts relevant to art. 3 (judgments are inputs). -/
structure Art3Facts where
  /-- belonged to the corporate bodies before nationalisation -/
  inCorporateBodies : Bool
  /-- judicial proceedings or official inquiries pending for wilful or grossly negligent acts -/
  proceedingsPending : Bool
  /-- already convicted for such acts -/
  convicted : Bool
  /-- "seguros indícios" of having benefited from such acts as co-author, accomplice or concealer -/
  benefitIndications : Bool
  /-- a ground for declaring bankruptcy (CPC art. 1147) occurred before nationalisation -/
  bankruptcyGround : Bool
  /-- unjustified abandonment (Constitution art. 87 n.º 2) -/
  unjustifiedAbandonment : Bool
  /-- a judicial process for the a)/b) liabilities was instituted by the end of the one-year period -/
  processInstitutedWithinYear : Bool
  /-- final (trânsito em julgado) conviction stating the loss of the indemnity -/
  finalConvictionWithEffect : Bool
  /-- bankruptcy declared afterwards -/
  bankruptcyDeclaredLater : Bool
  /-- the liquidation of the estate yields a right to indemnity -/
  liquidationYieldsIndemnity : Bool
  deriving Repr

/-- Source: Lei 80/1977 [decreto] art. 3 n.º 1 a) (vigor 1900-01-01). Former member of the corporate bodies with pending proceedings/inquiries or a conviction. -/
def caseA (f : Art3Facts) : Bool := f.inCorporateBodies && (f.proceedingsPending || f.convicted)

/-- Source: Lei 80/1977 [decreto] art. 3 n.º 1 b) (vigor 1900-01-01). Firm indications of having benefited from the acts of a) as co-author, accomplice or concealer. -/
def caseB (f : Art3Facts) : Bool := f.benefitIndications

/-- Status of the right to indemnity under art. 3. -/
inductive Art3Status
  | normal        -- the regime applies normally
  | suspended     -- liquidation (even provisional) suspended
  | definitiveOnly -- no provisional liquidation, definitive liquidation possible
  | excluded      -- no indemnity under the regime
  deriving DecidableEq, Repr

/-- Source: Lei 80/1977 [decreto] art. 3 n.º 1 a 4 (vigor 1900-01-01). Status on `asOf`, the one-year period ending on `yearEnd`: d) excludes; a)/b) suspend, deprive on a final conviction stating that effect, and lapse if no process was instituted within the year; c) bars provisional liquidation and allows definitive liquidation only after a later bankruptcy yielding an indemnity. -/
def art3Status (f : Art3Facts) (yearEnd asOf : Date) : Art3Status :=
  if f.unjustifiedAbandonment then .excluded
  else if (caseA f || caseB f) && f.finalConvictionWithEffect then .excluded
  else if (caseA f || caseB f) && (f.processInstitutedWithinYear || asOf ≤ yearEnd) then .suspended
  else if f.bankruptcyGround then
    (if f.bankruptcyDeclaredLater && f.liquidationYieldsIndemnity then .definitiveOnly else .excluded)
  else .normal

/-- Source: Lei 80/1977 [decreto] art. 3 n.º 2 e 4 (vigor 1900-01-01). Provisional liquidation is possible only under normal status. -/
def provisionalLiquidationAllowed (s : Art3Status) : Bool := s == .normal

/-- Source: Lei 80/1977 [decreto] art. 3 n.º 2 a 4 (vigor 1900-01-01). Definitive liquidation is possible under normal status or in the c) case of n.º 4. -/
def definitiveLiquidationAllowed (s : Art3Status) : Bool := s == .normal || s == .definitiveOnly

/-- Without a final conviction, a/b facts with no process instituted within the year no longer block the right after
the year ends (n.º 3), provided no c)/d) ground exists. -/
theorem art3_year_lapse (f : Art3Facts) (yearEnd asOf : Date)
    (hd : f.unjustifiedAbandonment = false) (hc : f.bankruptcyGround = false)
    (hconv : f.finalConvictionWithEffect = false) (hp : f.processInstitutedWithinYear = false)
    (hafter : yearEnd < asOf) : art3Status f yearEnd asOf = .normal := by
  have : ¬ asOf ≤ yearEnd := by
    intro h; exact absurd (Nat.lt_of_lt_of_le hafter h) (Nat.lt_irrefl _)
  simp [art3Status, hd, hc, hconv, hp, this]

/-- Before the year ends, a/b facts always suspend (even with no process yet). -/
theorem art3_suspended_during_year (f : Art3Facts) (yearEnd asOf : Date)
    (hd : f.unjustifiedAbandonment = false) (hconv : f.finalConvictionWithEffect = false)
    (hab : (caseA f || caseB f) = true) (hin : asOf ≤ yearEnd) :
    art3Status f yearEnd asOf = .suspended := by
  simp [art3Status, hd, hconv, hab, hin]

/-- A final conviction stating the effect excludes, whatever else holds, once a/b facts exist. -/
theorem art3_conviction_excludes (f : Art3Facts) (yearEnd asOf : Date)
    (hab : (caseA f || caseB f) = true) (hconv : f.finalConvictionWithEffect = true) :
    art3Status f yearEnd asOf = .excluded := by
  unfold art3Status; split <;> simp_all

/-- Provisional liquidation is never allowed when any ground of n.º 1 is present and still operative: in particular
the c) case never yields provisional liquidation. -/
theorem art3_bankruptcy_no_provisional (f : Art3Facts) (yearEnd asOf : Date) (hc : f.bankruptcyGround = true) :
    provisionalLiquidationAllowed (art3Status f yearEnd asOf) = false := by
  unfold art3Status provisionalLiquidationAllowed
  repeat' split
  all_goals simp_all

/-! ## Art. 5 — Verification and remittance of declarations -/

/-- Source: Lei 80/1977 [decreto] art. 5 n.º 1 (vigor 1900-01-01). The credit institutions send the verified declarations to the Junta do Crédito Público within 30 days after the end of the art. 4 n.º 3 filing period. -/
def art5RemittanceOnTime (filingPeriodEnd sentOn : Date) : Bool := withinDays filingPeriodEnd sentOn 30

/-- Source: Lei 80/1977 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Where both spouses are former holders, effective ownership follows their matrimonial property regime (the share under that regime is an input). -/
def art5EffectiveShare (bothSpousesHolders : Bool) (registeredShare shareUnderRegime : Cents) : Cents :=
  if bothSpousesHolders then shareUnderRegime else registeredShare

/-! ## Art. 7 — Late filing -/

/-- Source: Lei 80/1977 [decreto] art. 7 n.º 3 (vigor 1900-01-01). Effective filing deadline for arts. 4 and 6: the portaria's date, plus 60 days for migrant workers and their families resident abroad (in days since epoch). -/
def art7EffectiveDeadline (portariaDeadline : Date) (migrantAbroad : Bool) : Nat :=
  portariaDeadline.toDays + (if migrantAbroad then 60 else 0)

/-- Which article governs the declaration (decides the competent minister(s)). -/
inductive Declaration
  | shares   -- art. 4
  | agrarian -- art. 6
  deriving DecidableEq, Repr

/-- Deciding authority for a justification request. -/
inductive Decider
  | finance
  | financeAndAgriculture
  deriving DecidableEq, Repr

/-- Source: Lei 80/1977 [decreto] art. 7 n.º 2 (vigor 1900-01-01). The Minister of Finance decides for art. 4; the Ministers of Finance and of Agriculture and Fisheries for art. 6. A decision declaring the delay unjustified is always open to judicial appeal. -/
def art7Decider : Declaration → Decider
  | .shares => .finance
  | .agrarian => .financeAndAgriculture

/-- Source: Lei 80/1977 [decreto] art. 7 n.º 1 (vigor 1900-01-01). An unjustified late filing makes class XII conditions apply (`true`); otherwise the holder keeps the class of the art. 19 table. -/
def art7ClassXIIApplies (portariaDeadline filedOn : Date) (migrantAbroad delayJustified : Bool) : Bool :=
  decide (art7EffectiveDeadline portariaDeadline migrantAbroad < filedOn.toDays) && !delayJustified

/-- The migrant extension protects exactly the filings made within the 60 extra days. -/
theorem art7_migrant_extension (d f : Date)
    (h1 : d.toDays < f.toDays) (h2 : f.toDays ≤ d.toDays + 60) :
    art7ClassXIIApplies d f false false = true ∧ art7ClassXIIApplies d f true false = false := by
  simp [art7ClassXIIApplies, art7EffectiveDeadline]; omega

/-! ## Art. 9 — Provisional value of nationalised shares -/

/-- Source: Lei 80/1977 [decreto] art. 9 n.º 1 (vigor 1900-01-01). The Minister of Finance fixes the provisional value of shares by despacho in the Diário da República within 60 days of the law. -/
def art9DespachoOnTime (entry despachoPublished : Date) : Bool := withinDays entry despachoPublished 60

/-- Source: Lei 80/1977 [decreto] art. 9 n.º 2 (vigor 1900-01-01). The Junta do Crédito Público computes each holder's provisional indemnity within 30 days after the despacho's publication. -/
def art9ComputationOnTime (despachoPublished computedOn : Date) : Bool :=
  withinDays despachoPublished computedOn 30

/-- If both steps are on time, each holder's provisional value is computed within 90 days of the law. -/
theorem art9_total_bound (e p c : Date) (h1 : art9DespachoOnTime e p = true) (h2 : art9ComputationOnTime p c = true) :
    e.toDays ≤ c.toDays ∧ c.toDays ≤ e.toDays + 90 := by
  simp [art9DespachoOnTime, art9ComputationOnTime, withinDays] at h1 h2; omega

/-! ## Art. 10 — Provisional value for agrarian-reform property -/

/-- Source: Lei 80/1977 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Last day (days since epoch) for the joint despacho: 60 days after the expropriation portaria, or, if the expropriation had already taken place when the decree-law of art. 37 n.º 2 was published, 90 days after that publication. -/
def art10Deadline (portariaPublished decreeLawPublished : Date) : Nat :=
  if portariaPublished.toDays ≤ decreeLawPublished.toDays then decreeLawPublished.toDays + 90
  else portariaPublished.toDays + 60

/-- Source: Lei 80/1977 [decreto] art. 10 n.º 1 (vigor 1900-01-01). The joint despacho is on time. -/
def art10DespachoOnTime (portariaPublished decreeLawPublished despacho : Date) : Bool :=
  decide (despacho.toDays ≤ art10Deadline portariaPublished decreeLawPublished)

/-- Source: Lei 80/1977 [decreto] art. 10 n.º 2 (vigor 1900-01-01). The despachos are communicated to the Junta within 30 days, with full identification of the holders. -/
def art10CommunicationOk (despacho communicatedOn : Date) (holdersIdentified : Bool) : Bool :=
  withinDays despacho communicatedOn 30 && holdersIdentified

/-- An expropriation published the day after the decree-law gets an earlier deadline (DL + 61) than one published the
day before (DL + 90): the deadline is not monotone in the expropriation date. -/
theorem art10_later_expropriation_earlier_deadline (before dl after : Date)
    (hb : before.toDays + 1 = dl.toDays) (ha : after.toDays = dl.toDays + 1) :
    art10Deadline after dl = dl.toDays + 61 ∧ art10Deadline before dl = dl.toDays + 90 := by
  simp only [art10Deadline]
  constructor
  · rw [if_neg (by omega)]; omega
  · rw [if_pos (by omega)]

/-- The deadline is always at least 60 days after the expropriation portaria. -/
theorem art10_at_least_60 (p dl : Date) : p.toDays + 60 ≤ art10Deadline p dl := by
  simp only [art10Deadline]; split <;> omega

/-! ## Art. 17 — Communication of definitive values -/

/-- Source: Lei 80/1977 [decreto] art. 17 n.º 1 e 2 (vigor 1900-01-01). Definitive-value despachos are communicated to the Junta within 30 days; in the art. 15 case (agrarian reform) with the holders' full identification. -/
def art17CommunicationOk (despacho communicatedOn : Date) (art15Case holdersIdentified : Bool) : Bool :=
  withinDays despacho communicatedOn 30 && (!art15Case || holdersIdentified)

/-! ## Art. 20 — Cash payments -/

/-- Source: Lei 80/1977 [decreto] art. 20 n.º 2 (vigor 1900-01-01). Cash-payment ceiling for the preference: 50000$00, in centavos. -/
def art20PreferenceCeiling : Cents := 5000000

/-- Indemnities eligible for cash payment under the decree-law of art. 20 n.º 1. -/
inductive CashScope
  | classI
  | pendingFruits
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 80/1977 [decreto] art. 20 n.º 1 e 2 (vigor 1900-01-01). Preference in cash payments: a class I or pending-fruits indemnity, a payment up to 50000$00, a request to the Minister of Finance, and a total entitlement not above the upper limit of class III (annex table, a parameter). -/
def art20Preference (classIIIUpper : Cents) (scope : CashScope) (payment totalEntitlement : Cents)
    (requested : Bool) : Bool :=
  scope != .other && decide (payment ≤ art20PreferenceCeiling) && requested
    && decide (totalEntitlement ≤ classIIIUpper)

/-- Raising the total entitlement can only lose the preference (monotone). -/
theorem art20_monotone (u : Cents) (s : CashScope) (p t t' : Cents) (r : Bool) (ht : t ≤ t')
    (h : art20Preference u s p t' r = true) : art20Preference u s p t r = true := by
  simp only [art20Preference, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  refine ⟨⟨⟨h.1.1.1, h.1.1.2⟩, h.1.2⟩, ?_⟩
  unfold Cents at *; omega

/-! ## Art. 26 — The loan -/

/-- Source: Lei 80/1977 [decreto] art. 26 n.º 2 (vigor 1980-09-07). Ceiling of the «Obrigações do Tesouro, 1977 - Nacionalizações e expropriações»: 100 milhões de contos, in centavos. -/
def art26Ceiling : Cents := 100000000 * 1000 * 100

/-- Source: Lei 80/1977 [decreto] art. 26 n.º 2 e 3 (vigor 1980-09-07). An issue is allowed if the cumulative amount stays within the ceiling plus supplementary amounts the Assembleia da República has authorised; supplementary authorisations count only once the ceiling has proved insufficient. -/
def art26IssueAllowed (alreadyIssued newIssue arSupplementary : Cents) (ceilingInsufficient : Bool) : Bool :=
  decide (0 ≤ newIssue) &&
  decide (alreadyIssued + newIssue ≤ art26Ceiling + (if ceilingInsufficient then arSupplementary else 0))

/-- Without an Assembleia authorisation, nothing above 100 milhões de contos can be issued. -/
theorem art26_hard_cap (a n : Cents) (ins : Bool) (h : art26IssueAllowed a n 0 ins = true) :
    a + n ≤ art26Ceiling := by
  simp only [art26IssueAllowed, Bool.and_eq_true, decide_eq_true_eq] at h
  unfold art26Ceiling Cents at *
  cases ins <;> simp at h <;> omega

/-! ## Art. 37 — Implementing decree-law -/

/-- Source: Lei 80/1977 [decreto] art. 37 (vigor 1900-01-01). The Government fixes by decree-law, within 60 days, the coefficients 1 and 2 of DL 528/76 art. 5 and (on proposal of the Ministers of Finance and of Agriculture and Fisheries) the valuation criteria of art. 8 n.º 1 b) and c). -/
def art37DecreeLawOnTime (entry published : Date) : Bool := withinDays entry published 60

/-- If the art. 37 decree-law is on time, the 90-day branch of art. 10 ends at most 150 days after the law. -/
theorem art10_via_art37_bound (entry dl p : Date) (h : art37DecreeLawOnTime entry dl = true)
    (hp : p.toDays ≤ dl.toDays) : art10Deadline p dl ≤ entry.toDays + 150 := by
  simp [art37DecreeLawOnTime, withinDays] at h
  simp only [art10Deadline, if_pos hp]; omega

end Law.Acts.Lei_80_1977.P007
