import Law.Common
import Law.Fiscal.Jogo

/-!
# Decreto-Lei n.º 66/2015 (Regime Jurídico dos Jogos e Apostas Online, RJO, anexo I), batch 013

## Articles formalized
* [decreto] 6: re-evaluation of the RJO within two years of the first licence.
* [decreto] 7: transitional access of the current State-games / casino operators (requirements deemed met, 90-day
  window from entry into force, the anexo I conditions still apply, the gaming-only SA subsidiary and its control test).
* [decreto] 10: entry into force 60 days from publication (2015-04-29, from the DB header) = 2015-06-28.
* [anexo] 4: odds (≥ 1,00, two decimals), the two prize formulas of the «aposta à cota», «receita bruta», the
  «aposta mútua» split, the «jogador» age condition, pre-event vs live bets.
* [anexo] 11: Portuguese-language rule with legalised translation or waiver, the 10-day correction period and its
  sanction, prior hearing for unfavourable drafts.
* [anexo] 14: idoneidade (mandatory bars n.ºs 1, 2, 4; discretionary bar n.º 3; five-year look-back n.º 6;
  rehabilitation and justified override n.º 7; 30-day substitution of representatives n.º 9).
* [anexo] 17: cumulative conditions for issuing the licence, deadline of at least 10 days.
* [anexo] 18: cauções of € 500 000 and € 100 000, their review (60 %–90 % of the mean half-year balance; two months
  of mean IEJO), extinction of the IEJO debt, reinforcement deadline ≥ 30 days.
* [anexo] 20: three-year validity, three-year extensions, the six cumulative conditions, 90-day advance request.
* [anexo] 23: revocation grounds a)–k) (h): 2 muito graves or 4 graves within two years) and suspension.
* [anexo] 26: the deadlines and thresholds of n.º 1 p), s) and n.º 6 (24 h, 10 days, 60 % identifiable shares,
  30 days), and their match with the offences of arts. 57 n.º 1 g), h), i) and 58 n.º 1 e).
* [anexo] 29: 24-hour operation, days starting at 00:00:00, reduction only with authorisation (offence 58 n.º 1 g)).
* [anexo] 31 and 47 n.ºs 2-4: the 48 h + 48 h take-down chain; staff test bets despite art. 6 j).
* [anexo] 34: data kept in Portugal for 10 years, monthly report by day 15 (reusing `Law.Fiscal.Jogo.due15`).
* [anexo] 40: player account invariants (never negative, player-initiated, no transfers between players, one account
  per site, transfer on death within three days of the death certificate).
* [anexo] 49, 50, 52: penal frames and accessory penalties.
* [anexo] 57, 58: classification of every listed contra-ordenação (severity and offender).
* [anexo] 62: turnover for the art. 61 maxima (reusing `Law.Fiscal.Jogo.Tier`/`maxA`), and the short-period rule.
* [anexo] 67: accessory sanctions and their maximum durations; [anexo] 69: compulsory sanction cap.

## Modelling choices and readings
* Times: hours (`Nat`) for the 24 h / 48 h periods, day indices for the day periods (counting rules of the CPA are not
  modelled), `Date` for calendar dates; "N anos a contar de" is the same day N years later (`plusYears`).
* Judgment facts (regulator's assessment, "justificado", "suficientemente grave") are `Bool` inputs.
* Decreto 7 n.º 4: "participação maioritária no capital ou disponham de mais de metade dos votos e tenham possibilidade
  de designar mais de metade dos titulares do órgão de administração" read (A) `(capital ∨ votes) ∧ board` or
  (B) `capital ∨ (votes ∧ board)`; `subsidiary_readings_differ`. The test must hold for every period of validity.
* Anexo 18 n.º 3 b) "valor médio do IEJO durante o período de dois meses" is read as two months of the mean monthly
  IEJO (the alternative, one mean month, is half of it).
* Anexo 52 a): the "quando ... flagrante abuso desse cargo" condition is attached to the inhibition from management
  functions (it names "esse cargo"), not to the general interdiction.
* Anexo 62: art. 61 maxima are taken under reading A of `Law.Fiscal.Jogo` (`maxA`).

## Findings
* `refYear_conflict`, `max_depends_on_refYear`: art. 61 n.ºs 1, 2, 4 take the turnover "realizado no exercício
  imediatamente anterior ao da decisão condenatória", while art. 62 n.º 1, which defines that turnover "para efeitos do
  disposto nos n.ºs 1, 2 e 4 do artigo anterior", takes the receita bruta "apurada no exercício anterior ao da prática
  da infração". Whenever the infraction and the conviction fall in different years the two articles name different
  reference years, and the coima ceiling changes with the choice (e.g. muito grave: € 1 000 000 vs € 2 000 000).

## Notes (not findings)
* Anexo 14 n.º 4 says the convicted "São considerados não idóneos", but n.º 7 lets the regulator find them idóneos,
  with reasons, even without rehabilitation (`n4_not_mandatory`): n.º 4 is in effect a rebuttable bar.
* Anexo 23 h) is not monotone in seriousness: 4 graves trigger it but 1 muito grave + 3 graves do not
  (`revocation_h_not_monotone`); the open-ended ground k) can still cover the latter.
* Anexo 50 n.º 2 ("A negligência é punível") cannot apply: n.º 1 requires "a intenção de assegurar a sorte ou o
  azar" (`fraud_negligence_void`). Dead but harmless.
* Anexo 18 n.º 3: the reviewed caução a) follows only the player balances although n.º 1 a) also makes it guarantee
  coimas; with a nil mean balance it can be reviewed down to 0 (`caucao_review_no_floor`).
* Anexo 57 n.º 1 a) still says "declarado incapaz nos termos da lei civil", art. 6 d) (vigor 2019-02-10) says
  "maiores acompanhados"; and the operator offences of 57 n.º 1 a)-c) cover only art. 6 d)-h) persons, not those of
  a)-c), i), j) (only the player is liable, 57 n.º 3).
* Anexo 69 uses "volume de negócios", which art. 62 defines only for art. 61 n.ºs 1, 2, 4; modelled with the same
  receita bruta as an input. The compulsory sanction has no overall cap (`spc_unbounded`).

## Left out
Definitions without a computable content (anexo 4 e)-k), m)-p), r)-z) are carried only as descriptions), the content
of the regulator's models, regulations and certification procedure, the CPA hearing procedure.
-/

namespace Law.Acts.DL_66_2015.P013

open Law

/-- Same calendar day `n` years later (29 February maps to a non-existent 29 February, which orders between 28
February and 1 March, i.e. the period ends on 28 February). -/
def plusYears (d : Date) (n : Nat) : Date := ⟨d.y + n, d.m, d.d⟩

/-! ## Decreto: arts. 6, 7, 10 -/

/-- Publication date. Source: DL 66/2015 [decreto] art. 10 (vigor 1900-01-01). Diário da República n.º 83/2015,
Série I de 2015-04-29, as given in the DB header. -/
def publication : Date := ⟨2015, 4, 29⟩

/-- Source: DL 66/2015 [decreto] art. 10 (vigor 1900-01-01). Entry into force 60 days from publication. -/
def entryIntoForce (pub : Date) : Date := pub.addDays 60

theorem entryIntoForce_date : entryIntoForce publication = ⟨2015, 6, 28⟩ := by decide +kernel

/-- Source: DL 66/2015 [decreto] art. 6 (vigor 1900-01-01). The regulator's re-evaluation of the RJO (sent to the
tourism minister) is due at most two years after the issue of the first licence. -/
def reevaluationOnTime (firstLicence reevaluation : Date) : Bool :=
  decide (reevaluation ≤ plusYears firstLicence 2)

/-- Source: DL 66/2015 [decreto] art. 7 n.ºs 1-2 (vigor 1900-01-01). An entity authorised to run the State social
games or casino games may apply with idoneidade and technical / economic capacity deemed met, if it applies to the
regulator within 90 consecutive days from the entry into force. -/
def transitionalApplicable (stateGames casino : Bool) (eif request : Date) : Bool :=
  (stateGames || casino) && decide (eif ≤ request) && decide (request ≤ eif.addDays 90)

/-- The last day of the transitional window: 2015-09-26. -/
theorem transitional_last_day :
    transitionalApplicable true false (entryIntoForce publication) ⟨2015, 9, 26⟩ = true ∧
    transitionalApplicable true false (entryIntoForce publication) ⟨2015, 9, 27⟩ = false := by decide

/-- The art. 14-16 requirements as assessed: deemed met for transitional applicants.
Source: DL 66/2015 [decreto] art. 7 n.º 1 (vigor 1900-01-01). -/
def requirementsMet (transitional assessedIdoneity assessedTechnical assessedFinancial : Bool) : Bool :=
  transitional || (assessedIdoneity && assessedTechnical && assessedFinancial)

/-- Snapshot of the subsidiary's control in one period (fractions `num/den`; strict majority = more than half).
Source: DL 66/2015 [decreto] art. 7 n.º 4 (vigor 1900-01-01). -/
structure Control where
  capital : Nat      -- capital held by the qualifying entities
  capitalTotal : Nat
  votes : Nat
  votesTotal : Nat
  board : Nat        -- board members they can appoint
  boardTotal : Nat
  deriving Repr

def maj (a total : Nat) : Bool := decide (total < 2 * a)

/-- Reading A: (capital majority or vote majority) and power to appoint most of the board. -/
def controlA (c : Control) : Bool :=
  (maj c.capital c.capitalTotal || maj c.votes c.votesTotal) && maj c.board c.boardTotal

/-- Reading B: capital majority, or (vote majority and power to appoint most of the board). -/
def controlB (c : Control) : Bool :=
  maj c.capital c.capitalTotal || (maj c.votes c.votesTotal && maj c.board c.boardTotal)

/-- Source: DL 66/2015 [decreto] art. 7 n.º 4 (vigor 1900-01-01). A gaming-only SA set up by the n.º 1 entities
benefits from n.º 1 if the control test holds in every period of the licence's validity. -/
def subsidiaryBenefits (control : Control → Bool) (gamingOnly : Bool) (periods : List Control) : Bool :=
  gamingOnly && periods.all control

/-- **The two readings of art. 7 n.º 4 differ**: B is weaker than A (every A-controlled SA is B-controlled), and a
60 % shareholder appointing only 2 of 5 directors qualifies under B but not A. -/
theorem subsidiary_readings_differ :
    (∀ c, controlA c = true → controlB c = true) ∧
    (controlB ⟨60, 100, 60, 100, 2, 5⟩ = true ∧ controlA ⟨60, 100, 60, 100, 2, 5⟩ = false) := by
  refine ⟨?_, by decide⟩
  intro c h
  simp only [controlA, controlB, Bool.and_eq_true, Bool.or_eq_true] at *
  rcases h with ⟨h1 | h1, h2⟩
  · exact Or.inl h1
  · exact Or.inr ⟨h1, h2⟩

/-! ## Anexo art. 4: definitions with computable content -/

/-- Source: DL 66/2015 [anexo] art. 4 a) (vigor 1900-01-01). Odds in hundredths (two decimals): valid iff ≥ 1,00. -/
def oddsValid (oddsHundredths : Nat) : Bool := decide (100 ≤ oddsHundredths)

/-- Source: DL 66/2015 [anexo] art. 4 a) (vigor 1900-01-01). Prize of a winning bet against the operator: stake ×
odds (units: hundredths of a cent). -/
def prizeCota (stake : Cents) (oddsHundredths : Nat) : Int := stake * oddsHundredths

/-- Source: DL 66/2015 [anexo] art. 4 a) (vigor 1900-01-01). Prize of a player-vs-player bet: stake × coefficient
minus the operator's predefined commission (hundredths of a cent). -/
def prizeP2P (stake : Cents) (coefHundredths : Nat) (commission : Cents) : Int :=
  stake * coefHundredths - commission * 100

/-- **A winning bet against the operator at valid odds never returns less than the stake** (∀ stake ≥ 0). -/
theorem prizeCota_ge_stake (s : Cents) (o : Nat) (hs : 0 ≤ s) (ho : oddsValid o = true) :
    s * 100 ≤ prizeCota s o := by
  simp [oddsValid, prizeCota] at *
  have : (100 : Int) ≤ o := by exact_mod_cast ho
  have := Int.mul_le_mul_of_nonneg_left this hs
  omega

/-- Source: DL 66/2015 [anexo] art. 4 u) (vigor 1900-01-01). Receita bruta = total stakes − prizes awarded. -/
def receitaBruta (stakes prizes : Cents) : Cents := stakes - prizes

/-- Source: DL 66/2015 [anexo] art. 4 d) (vigor 1900-01-01). Mutual bet: a percentage `p` (milli-percent) of the pool
goes to prizes, the remainder to the operator (units 10⁻⁵ cent). -/
def mutualSplit (pool : Cents) (p : Rate) : Int × Int := (pool * p, pool * (100000 - p))

/-- For a mutual bet the receita bruta is exactly the operator's remainder (∀ pool, rate). -/
theorem mutual_receita (pool : Cents) (p : Rate) :
    receitaBruta (pool * 100000) (mutualSplit pool p).1 = (mutualSplit pool p).2 := by
  simp [receitaBruta, mutualSplit, Int.mul_sub]

/-- Source: DL 66/2015 [anexo] art. 4 l) (vigor 1900-01-01). A «jogador» is an adult (`majorityAge` is the civil-law
age of majority, a parameter). -/
def isJogador (age majorityAge : Nat) : Bool := decide (majorityAge ≤ age)

inductive BetMoment | preEvent | live
  deriving DecidableEq, Repr

/-- Source: DL 66/2015 [anexo] art. 4 q) (vigor 1900-01-01). A bet is pre-event if placed at the latest at the start
of the event(s), live if placed during them; otherwise outside the betting moment (`none`). -/
def betMoment (t eventStart eventEnd : Nat) : Option BetMoment :=
  if t ≤ eventStart then some .preEvent else if t ≤ eventEnd then some .live else none

/-! ## Anexo art. 11: licence procedure -/

/-- Source: DL 66/2015 [anexo] art. 11 n.ºs 2-4 (vigor 1900-01-01). A document is admissible if in Portuguese, or
with a legalised Portuguese translation, or if the regulator waived the translation at the applicant's request. -/
def documentAdmissible (inPortuguese legalisedTranslation waiverGranted : Bool) : Bool :=
  inPortuguese || legalisedTranslation || waiverGranted

inductive CorrectionOutcome | proceeds | rejectionOrPartialGrant
  deriving DecidableEq, Repr

/-- Source: DL 66/2015 [anexo] art. 11 n.º 5 (vigor 1900-01-01). After notification of correctable defects (day
`notified`), the applicant has 10 days to correct; otherwise the application is rejected or partially granted. -/
def correctionOutcome (notified : Nat) (corrected : Option Nat) : CorrectionOutcome :=
  match corrected with
  | some d => if notified ≤ d ∧ d ≤ notified + 10 then .proceeds else .rejectionOrPartialGrant
  | none => .rejectionOrPartialGrant

/-- Source: DL 66/2015 [anexo] art. 11 n.ºs 6-7 (vigor 1900-01-01). Prior hearing (CPA) is due iff the draft final
decision is wholly or partly unfavourable. -/
def priorHearingRequired (wholyFavourable : Bool) : Bool := !wholyFavourable

/-! ## Anexo art. 14: idoneidade -/

/-- A final criminal conviction of the kinds listed in n.º 4 a)-k) (the list itself is not enumerated: `listed`). -/
structure CrimeConviction where
  listed : Bool
  final : Date              -- trânsito em julgado
  rehabilitated : Bool      -- under Lei 57/98 arts. 15-16 (an input)
  deriving Repr

/-- Source: DL 66/2015 [anexo] art. 14 n.º 6 (vigor 1900-01-01). Only convictions final for less than five years count. -/
def recent (assess final : Date) : Bool := decide (assess < plusYears final 5)

structure IdoneityFacts where
  insolvencyOrAnalogous : Bool    -- n.º 1 (incl. pending proceedings and recovery / PER plans)
  tradeBanInForce : Bool          -- n.º 2
  crimes : List CrimeConviction   -- n.º 4 (own or, per n.º 5, as / of the legal representative)
  coConvictions : List Date       -- n.º 3: final convictions for intentional grave / muito grave RJO offences
  regulatorDisqualifiesN3 : Bool  -- n.º 3 "podem ser considerados não idóneos"
  regulatorOverridesN4 : Bool     -- n.º 7 justified finding of idoneidade despite n.º 4
  deriving Repr

/-- Source: DL 66/2015 [anexo] art. 14 n.ºs 4, 6, 7 (vigor 1900-01-01). A relevant, unrehabilitated listed conviction. -/
def crimeBar (assess : Date) (f : IdoneityFacts) : Bool :=
  f.crimes.any (fun c => c.listed && recent assess c.final && !c.rehabilitated)

/-- Source: DL 66/2015 [anexo] art. 14 n.ºs 3, 6 (vigor 1900-01-01). Two recent CO convictions open the discretionary bar. -/
def coBarOpen (assess : Date) (f : IdoneityFacts) : Bool :=
  decide (2 ≤ (f.coConvictions.filter (fun d => recent assess d)).length)

/-- Source: DL 66/2015 [anexo] art. 14 n.ºs 1-7 (vigor 1900-01-01). Idoneidade of a legal person / its
representatives at date `assess`. -/
def idoneo (assess : Date) (f : IdoneityFacts) : Bool :=
  !f.insolvencyOrAnalogous && !f.tradeBanInForce &&
  (!crimeBar assess f || f.regulatorOverridesN4) &&
  !(coBarOpen assess f && f.regulatorDisqualifiesN3)

/-- **Art. 14 n.º 4 is not a mandatory bar**: with a recent, unrehabilitated listed conviction the person is still
idóneo when the regulator overrides under n.º 7 (and is not otherwise barred). -/
theorem n4_not_mandatory :
    ∃ assess f, crimeBar assess f = true ∧ idoneo assess f = true :=
  ⟨⟨2020, 1, 1⟩, ⟨false, false, [⟨true, ⟨2019, 1, 1⟩, false⟩], [], false, true⟩, by decide, by decide⟩

/-- **Old convictions never bar** (∀ facts): if every conviction became final at least five years before `assess`,
neither the n.º 4 nor the n.º 3 bar can operate. -/
theorem old_convictions_irrelevant (assess : Date) (f : IdoneityFacts)
    (hc : ∀ c ∈ f.crimes, recent assess c.final = false) (hd : ∀ d ∈ f.coConvictions, recent assess d = false) :
    crimeBar assess f = false ∧ coBarOpen assess f = false := by
  constructor
  · simp only [crimeBar, List.any_eq_false]
    intro c hm; simp [hc c hm]
  · have : f.coConvictions.filter (fun d => recent assess d) = [] := by
      rw [List.filter_eq_nil_iff]; intro d hm; simp [hd d hm]
    simp [coBarOpen, this]

/-- Source: DL 66/2015 [anexo] art. 14 n.º 9 (vigor 1900-01-01). A legal person whose representative became non-idóneo
may lose idoneidade only if it did not replace them within 30 days of learning of the fact (day indices). -/
def mayLoseForRepresentative (knowledge : Nat) (replaced : Option Nat) : Bool :=
  match replaced with
  | some d => decide (knowledge + 30 < d)
  | none => true

/-! ## Anexo arts. 17, 18: issue of the licence, cauções -/

/-- Source: DL 66/2015 [anexo] art. 17 n.º 2 (vigor 1900-01-01). The licence is issued only if the technical system
is certified and approved and, within the period fixed by the regulator (at least 10 days, counted from day 0), the
cauções are lodged, any RJO coimas owed are paid and the issue fee is paid. -/
def licenceIssuable (certified : Bool) (fixedDays : Nat) (caucoes fee : Option Nat) (coimasOwed : Bool)
    (coimasPaid : Option Nat) : Bool :=
  let within := fun (o : Option Nat) => match o with | some d => decide (d ≤ fixedDays) | none => false
  certified && decide (10 ≤ fixedDays) && within caucoes && within fee && (!coimasOwed || within coimasPaid)

/-- **A transitional applicant still needs the anexo I conditions** (decreto art. 7 n.º 3): without certification no
licence issues, whatever the other inputs. -/
theorem transitional_needs_certification (n : Nat) (a b : Option Nat) (o : Bool) (c : Option Nat) :
    licenceIssuable false n a b o c = false := by simp [licenceIssuable]

/-- Source: DL 66/2015 [anexo] art. 18 n.º 1 a) (vigor 1900-01-01). Initial caução for legal obligations: € 500 000. -/
def caucaoObligations : Cents := 50000000
/-- Source: DL 66/2015 [anexo] art. 18 n.º 1 b) (vigor 1900-01-01). Initial caução for the IEJO: € 100 000. -/
def caucaoIEJO : Cents := 10000000

/-- Source: DL 66/2015 [anexo] art. 18 n.º 3 a) (vigor 1900-01-01). Reviewed caução a): between 60 % and 90 % of the
mean half-yearly balance of the player accounts (review from six months after the start of operation). -/
def reviewedObligationsOk (meanBalance amount : Cents) : Bool :=
  decide (60 * meanBalance ≤ 100 * amount ∧ 100 * amount ≤ 90 * meanBalance)

/-- Source: DL 66/2015 [anexo] art. 18 n.º 3 b) (vigor 1900-01-01). Reviewed IEJO caução: two months of mean IEJO. -/
def reviewedIEJO (meanMonthlyIEJO : Cents) : Cents := 2 * meanMonthlyIEJO

/-- Source: DL 66/2015 [anexo] art. 18 n.º 3 (vigor 1900-01-01). The review takes place from six months after the
start of operation (months). -/
def reviewAllowed (startMonth month : Nat) : Bool := decide (startMonth + 6 ≤ month)

/-- **No floor on the reviewed caução a)** (∀ admissible amount): with a nil mean balance it is 0, and the initial
€ 500 000 is admissible only for mean balances between € 555 555,56 and € 833 333,33. -/
theorem caucao_review_no_floor (m : Cents) :
    reviewedObligationsOk 0 0 = true ∧
    (reviewedObligationsOk m caucaoObligations = true ↔ 9 * m ≥ 500000000 ∧ 6 * m ≤ 500000000) := by
  refine ⟨by decide, ?_⟩
  simp only [reviewedObligationsOk, caucaoObligations, decide_eq_true_eq]; unfold Cents at *; omega

/-- Source: DL 66/2015 [anexo] art. 18 n.º 5 (vigor 1900-01-01). Executing the IEJO caução extinguishes the
obligation if the obligation is at most the caução. -/
def iejoExtinguished (debt caucao : Cents) : Bool := decide (debt ≤ caucao)

/-- Source: DL 66/2015 [anexo] art. 18 n.º 7 (vigor 1900-01-01). Reinforcement period fixed by the regulator: ≥ 30
days; reinforced in time iff done within it. -/
def reinforcedInTime (fixedDays : Nat) (ordered : Nat) (done : Option Nat) : Bool :=
  decide (30 ≤ fixedDays) && match done with | some d => decide (d ≤ ordered + fixedDays) | none => false

/-! ## Anexo art. 20: validity and extension -/

/-- Source: DL 66/2015 [anexo] art. 20 n.ºs 1-2 (vigor 1900-01-01). Expiry after the initial three years and `n`
three-year extensions. -/
def expiry (issue : Date) (n : Nat) : Date := plusYears issue (3 * (n + 1))

structure ExtensionConditions where
  contributionsAndTaxRegular : Bool     -- a)
  requirements14to16 : Bool             -- b)
  feePaid : Bool                        -- c)
  noCoimasOwed : Bool                   -- d)
  reinforcementOrderMet : Bool          -- e)
  noDeficiencyConviction : Bool         -- f)
  deriving Repr

/-- Source: DL 66/2015 [anexo] art. 20 n.ºs 3-4 (vigor 1900-01-01). Extension only if all of a)-f) hold and the
request is made at least 90 days before the end of the period in course. -/
def extensionAllowed (c : ExtensionConditions) (request term : Date) : Bool :=
  c.contributionsAndTaxRegular && c.requirements14to16 && c.feePaid && c.noCoimasOwed &&
  c.reinforcementOrderMet && c.noDeficiencyConviction && decide (request.addDays 90 ≤ term)

theorem expiry_example : expiry ⟨2015, 7, 1⟩ 2 = ⟨2024, 7, 1⟩ := rfl

/-! ## Anexo art. 23: revocation and suspension -/

/-- Source: DL 66/2015 [anexo] art. 23 n.º 1 h) (vigor 1900-01-01). Within a two-year period: two final muito grave
convictions or four grave ones. -/
def groundH (muitoGraves graves : Nat) : Bool := decide (2 ≤ muitoGraves ∨ 4 ≤ graves)

structure RevocationFacts where
  falseDeclarations : Bool    -- a)
  art14Situation : Bool       -- b)
  fails15or16 : Bool          -- c)
  unauthorisedTransfer : Bool -- d)
  technicalFailure : Bool     -- e)
  notHomologatedArt25 : Bool  -- f)
  caucaoNotReinforced : Bool  -- g)
  mgInTwoYears : Nat          -- h)
  gInTwoYears : Nat           -- h)
  amlViolation : Bool         -- i) grave or repeated
  unjustifiedNoncompliance : Bool -- j)
  incapacity : Bool           -- k)
  deriving Repr

/-- Source: DL 66/2015 [anexo] art. 23 n.º 1 (vigor 1900-01-01). Some revocation ground exists. -/
def revocationGround (f : RevocationFacts) : Bool :=
  f.falseDeclarations || f.art14Situation || f.fails15or16 || f.unauthorisedTransfer || f.technicalFailure ||
  f.notHomologatedArt25 || f.caucaoNotReinforced || groundH f.mgInTwoYears f.gInTwoYears || f.amlViolation ||
  f.unjustifiedNoncompliance || f.incapacity

inductive LicenceMeasure | revoke | suspend
  deriving DecidableEq, Repr

/-- Source: DL 66/2015 [anexo] art. 23 n.ºs 1-2 (vigor 1900-01-01). Measures open to the regulator: revocation when a
ground exists; suspension instead when the ground is not serious enough for revocation. -/
def measuresAvailable (f : RevocationFacts) (seriousEnough : Bool) : List LicenceMeasure :=
  if revocationGround f then (if seriousEnough then [.revoke] else [.suspend]) else []

/-- **Ground h) is not monotone in seriousness**: 4 graves trigger it, but upgrading one of them to muito grave
(1 + 3) removes the ground. -/
theorem revocation_h_not_monotone : groundH 0 4 = true ∧ groundH 1 3 = false := by decide

/-! ## Anexo arts. 26, 29, 31, 34, 40, 47: operating obligations -/

/-- Source: DL 66/2015 [anexo] art. 26 n.º 1 p) (vigor 2018-01-01). Self-excluded players reported within 24 hours
of receiving the communication (hours). -/
def selfExclusionReported (received : Nat) (reported : Option Nat) : Bool :=
  match reported with | some h => decide (h ≤ received + 24) | none => false

/-- Source: DL 66/2015 [anexo] art. 26 n.º 1 s) (vigor 2018-01-01). Change in the governing bodies communicated
within 10 days of the change. -/
def bodiesChangeCommunicated (change : Nat) (communicated : Option Nat) : Bool :=
  match communicated with | some d => decide (d ≤ change + 10) | none => false

/-- Source: DL 66/2015 [anexo] art. 26 n.º 6 (vigor 2018-01-01). At least 60 % of the share capital in shares whose
holders the issuer can identify at all times. -/
def identifiableSharesOk (identifiable capital : Nat) : Bool := decide (60 * capital ≤ 100 * identifiable)

/-- Source: DL 66/2015 [anexo] art. 26 n.º 6 (vigor 2018-01-01). Acquisition / transfer / encumbrance of those shares
communicated within 30 days of the company learning of it. -/
def shareDealCommunicated (known : Nat) (communicated : Option Nat) : Bool :=
  match communicated with | some d => decide (d ≤ known + 30) | none => false

/-- Source: DL 66/2015 [anexo] art. 29 (vigor 1900-01-01). Operation 24 h a day, every day; the gaming day runs from
00:00:00 (seconds since midnight of day 0 ↦ day index). Opening fewer hours needs the regulator's authorisation. -/
def gamingDay (secondsSinceDay0 : Nat) : Nat := secondsSinceDay0 / 86400

def hoursCompliant (hoursOpen : Nat) (authorised : Bool) : Bool := decide (24 ≤ hoursOpen) || authorised

/-- Source: DL 66/2015 [anexo] art. 31 n.º 1 (vigor 1900-01-01). An intermediary complies with a blocking order if it
does so within 48 hours of the notification. -/
def ispCompliant (notified : Nat) (done : Option Nat) : Bool :=
  match done with | some h => decide (h ≤ notified + 48) | none => false

/-- Source: DL 66/2015 [anexo] art. 47 n.ºs 2-3 (vigor 1900-01-01). The unlicensed operator has 48 hours from
notification to cease; the intermediaries are notified (art. 31) only once that period has elapsed without cessation. -/
def ispNotificationAllowed (operatorNotified t : Nat) (ceased : Bool) : Bool :=
  decide (operatorNotified + 48 ≤ t) && !ceased

/-- **The statutory take-down chain takes at least 96 hours** (∀): an intermediary may lawfully be required to block
no earlier than 96 h after the operator was notified, and 96 h is attainable. -/
theorem takedown_chain (opN ispN : Nat) (h : ispNotificationAllowed opN ispN false = true) :
    opN + 96 ≤ ispN + 48 ∧ ispNotificationAllowed opN (opN + 48) false = true := by
  simp [ispNotificationAllowed] at *; omega

/-- Source: DL 66/2015 [anexo] art. 47 n.º 4 (vigor 1900-01-01); art. 6 j) (vigor 2019-02-10). Regulator staff with
those duties may not bet, except within audit / control actions on the technical system. -/
def staffMayBet (regulatorStaffWithDuties inAudit : Bool) : Bool := !regulatorStaffWithDuties || inAudit

/-- Source: DL 66/2015 [anexo] art. 34 e) (vigor 1900-01-01). Monthly activity report for month `m` of year `y` due by
day 15 of the next month (same date rule as `Law.Fiscal.Jogo.due15`). -/
def reportDue (y m : Nat) : Date := Law.Fiscal.Jogo.due15 y m

/-- Source: DL 66/2015 [anexo] art. 34 c), d) (vigor 1900-01-01). Data on the activity stored in Portugal for 10
years: compliant iff stored nationally and not deleted before the 10 years. -/
def storageCompliant (inPortugal : Bool) (recorded deleted : Date) : Bool :=
  inPortugal && decide (plusYears recorded 10 ≤ deleted)

/-- Player-account movement requests. -/
inductive AccountOp
  | credit (amount : Cents)              -- deposit, prize
  | debit (amount : Cents)               -- stake, withdrawal to the player's payment account
  | transferToPlayer (amount : Cents)    -- to another player's account
  deriving Repr

/-- Source: DL 66/2015 [anexo] art. 40 n.ºs 3-5 (vigor 1900-01-01). A movement is applied only if initiated by the
player, is not a transfer to another player, and does not make the balance negative; else rejected (`none`). -/
def applyOp (bal : Cents) (playerInitiated : Bool) : AccountOp → Option Cents
  | .credit a => if playerInitiated ∧ 0 ≤ a then some (bal + a) else none
  | .debit a => if playerInitiated ∧ 0 ≤ a ∧ a ≤ bal then some (bal - a) else none
  | .transferToPlayer _ => none

/-- **The account can never go negative** (∀ balance, operation): any accepted movement from a non-negative balance
leaves a non-negative balance, and transfers between players are always refused. -/
theorem applyOp_nonneg (bal : Cents) (p : Bool) (op : AccountOp) (b' : Cents) (hb : 0 ≤ bal)
    (h : applyOp bal p op = some b') : 0 ≤ b' := by
  cases op with
  | credit a => simp [applyOp] at h; obtain ⟨⟨_, _⟩, rfl⟩ := h; unfold Cents at *; omega
  | debit a => simp [applyOp] at h; obtain ⟨⟨_, _, _⟩, rfl⟩ := h; unfold Cents at *; omega
  | transferToPlayer a => simp [applyOp] at h

/-- Source: DL 66/2015 [anexo] art. 40 n.º 2 (vigor 1900-01-01). At most one account per player per site. -/
def oneAccountPerSite (accounts : List (Nat × Nat)) : Bool :=
  accounts.all (fun a => decide ((accounts.filter (· == a)).length ≤ 1))

/-- Source: DL 66/2015 [anexo] art. 40 n.º 6 (vigor 1900-01-01). On the player's death the balance goes to the
player's payment account within three days of presentation of the death certificate. -/
def deathTransferOnTime (presented : Nat) (done : Option Nat) : Bool :=
  match done with | some d => decide (d ≤ presented + 3) | none => false

/-! ## Anexo arts. 49, 50, 52: crimes -/

inductive Penalty | prison (months : Nat) | fine (days : Nat)
  deriving Repr

/-- Source: DL 66/2015 [anexo] art. 49 n.º 1 (vigor 1900-01-01). Unlicensed online gaming: prison up to five years
or a fine up to 500 days (negligence and attempt punishable, n.ºs 2-3). -/
def illicitExploitationOk : Penalty → Bool
  | .prison m => decide (m ≤ 60)
  | .fine d => decide (d ≤ 500)

/-- Source: DL 66/2015 [anexo] art. 50 n.º 1 (vigor 1900-01-01). Fraud: prison 3 to 8 years or a fine up to 600 days. -/
def fraudOk : Penalty → Bool
  | .prison m => decide (36 ≤ m ∧ m ≤ 96)
  | .fine d => decide (d ≤ 600)

/-- Source: DL 66/2015 [anexo] art. 50 n.ºs 1-2 (vigor 1900-01-01). The offence requires tampering with the intention
of securing luck or bad luck; `negligent` describes the mental state. -/
def fraudTypical (tampered intentToSecureLuck : Bool) : Bool := tampered && intentToSecureLuck

/-- **Art. 50 n.º 2 has no field of application**: negligence excludes intention, so no negligent conduct is typical. -/
theorem fraud_negligence_void (t : Bool) : fraudTypical t false = false := by simp [fraudTypical]

/-- **The fraud frame is not wider than illicit exploitation in every respect**: its prison maximum is higher, yet a
prison sentence of 1 to 35 months is admissible only for art. 49. -/
theorem frames_compare :
    illicitExploitationOk (.prison 35) = true ∧ fraudOk (.prison 35) = false ∧
    fraudOk (.prison 96) = true ∧ illicitExploitationOk (.prison 96) = false := by decide

/-- Source: DL 66/2015 [anexo] art. 52 (vigor 1900-01-01). Accessory penalties only together with a prison or fine
sentence: interdiction of the related activity ≤ 5 years; inhibition from management functions in gaming entities
only for flagrant abuse of the position or grave breach of its duties; publication of the judgment. -/
def accessoryOk (mainPenalty : Bool) (interdictionMonths : Nat) (managementInhibition flagrantAbuse : Bool) : Bool :=
  mainPenalty && decide (interdictionMonths ≤ 60) && (!managementInhibition || flagrantAbuse)

/-! ## Anexo arts. 57, 58: contra-ordenações -/

inductive Severity | grave | leve
  deriving DecidableEq, Repr

inductive Offender | operator | intermediary | prohibitedPerson | player | operatorStaff | anyPlayer
  deriving DecidableEq, Repr

/-- The listed contra-ordenações (alínea letters as in the statute). -/
inductive Offence
  | g1 (alinea : Char)   -- art. 57 n.º 1 a)-t)
  | g2 | g3 | g4         -- art. 57 n.ºs 2, 3, 4
  | g5 (alinea : Char)   -- art. 57 n.º 5 a)-b)
  | l1 (alinea : Char)   -- art. 58 n.º 1 a)-r)
  | l2                   -- art. 58 n.º 2
  deriving DecidableEq, Repr

/-- Source: DL 66/2015 [anexo] art. 57 (vigor 1900-01-01). Source: DL 66/2015 [anexo] art. 58 (vigor 1900-01-01).
Whether an offence label exists, its severity and the offender. -/
def classify : Offence → Option (Severity × Offender)
  | .g1 c => if 'a' ≤ c ∧ c ≤ 't' then some (.grave, .operator) else none
  | .g2 => some (.grave, .intermediary)
  | .g3 => some (.grave, .prohibitedPerson)
  | .g4 => some (.grave, .player)
  | .g5 c => if c = 'a' ∨ c = 'b' then some (.grave, .operatorStaff) else none
  | .l1 c => if 'a' ≤ c ∧ c ≤ 'r' then some (.leve, .operator) else none
  | .l2 => some (.leve, .anyPlayer)

/-- The offence (if any) of an operator that misses an art. 26 obligation modelled above. -/
def art26Offences (selfExcl bodies shares deal : Bool) : List Offence :=
  (if selfExcl then [] else [.l1 'e']) ++ (if bodies then [] else [.g1 'g']) ++
  (if shares then [] else [.g1 'h']) ++ (if deal then [] else [.g1 'i'])

/-- **The art. 26 obligations and the offences use the same thresholds** (∀ times): missing the 24 h self-exclusion
report is the leve 58 n.º 1 e); missing the 10-day / 60 % / 30-day rules are the graves 57 n.º 1 g), h), i). -/
theorem art26_offences_classified (r rep c com i cap k d : _) :
    ∀ o ∈ art26Offences (selfExclusionReported r rep) (bodiesChangeCommunicated c com)
      (identifiableSharesOk i cap) (shareDealCommunicated k d),
      (classify o).isSome = true := by
  intro o ho
  simp only [art26Offences, List.mem_append] at ho
  rcases ho with ((h | h) | h) | h <;> split at h <;> simp_all [classify] <;> subst h <;> decide

/-- The operator offence of art. 58 n.º 1 g) arises exactly when art. 29 is breached. -/
def art29Offence (hoursOpen : Nat) (authorised : Bool) : Option Offence :=
  if hoursCompliant hoursOpen authorised then none else some (.l1 'g')

/-! ## Anexo arts. 62, 67, 69: turnover, accessory and compulsory sanctions -/

/-- Revenue figure used for the art. 61 maxima. -/
structure Turnover where
  receitaBruta : Cents
  fullYear : Bool        -- false: based on a period shorter than the economic year
  deriving Repr

/-- Source: DL 66/2015 [anexo] art. 62 (vigor 1900-01-01). Maximum coima of an art. 61 tier (n.ºs 1, 2, 4), units
10⁻⁵ cent: with a full-year receita bruta, the turnover-linked maximum; otherwise only the absolute maximum. -/
def max62 (t : Law.Fiscal.Jogo.Tier) (v : Turnover) : Int :=
  if v.fullYear then Law.Fiscal.Jogo.maxA t v.receitaBruta else t.fixedMax * 100000

/-- Source: DL 66/2015 [anexo] art. 61 n.ºs 1, 2, 4 (vigor 1900-01-01). Reference year of the turnover: the year
before the conviction. -/
def refYear61 (infractionYear decisionYear : Nat) : Nat := let _ := infractionYear; decisionYear - 1
/-- Source: DL 66/2015 [anexo] art. 62 n.º 1 (vigor 1900-01-01). Reference year: the year before the infraction. -/
def refYear62 (infractionYear decisionYear : Nat) : Nat := let _ := decisionYear; infractionYear - 1

/-- **Finding: arts. 61 and 62 name different reference years** whenever the infraction and the conviction fall in
different years (∀ years ≥ 1). -/
theorem refYear_conflict (i d : Nat) (hi : 1 ≤ i) (hd : 1 ≤ d) :
    refYear61 i d = refYear62 i d ↔ i = d := by
  simp [refYear61, refYear62]; omega

/-- **The choice changes the ceiling**: a muito grave offence by an operator with € 2 M of receita bruta in the year
before the infraction and € 20 M in the year before the conviction has a maximum of € 1 000 000 under art. 62 and
€ 2 000 000 under art. 61. -/
theorem max_depends_on_refYear :
    max62 Law.Fiscal.Jogo.muitoGrave ⟨200000000, true⟩ = 100000000 * 100000 ∧
    max62 Law.Fiscal.Jogo.muitoGrave ⟨2000000000, true⟩ = 200000000 * 100000 := by decide

/-- **Short first year cliff** (∀ tier, receita): a partial-year receita bruta never raises the maximum above the
absolute one, while the same receita over a full year may. -/
theorem short_period_cap (t : Law.Fiscal.Jogo.Tier) (r : Cents) :
    max62 t ⟨r, false⟩ = t.fixedMax * 100000 ∧ max62 t ⟨r, false⟩ ≤ max62 t ⟨r, true⟩ := by
  simp only [max62, Law.Fiscal.Jogo.maxA]; simp; split <;> omega

/-- Source: DL 66/2015 [anexo] art. 67 (vigor 1900-01-01). Accessory sanctions (only if gravity and fault justify
them): suspension of the online activity ≤ 6 months and exclusion from procedures ≤ 2 years, counted from the final
conviction (months). -/
def accessorySanctionOk (justified : Bool) (suspensionMonths exclusionMonths : Nat) : Bool :=
  justified && decide (suspensionMonths ≤ 6) && decide (exclusionMonths ≤ 24)

/-- Source: DL 66/2015 [anexo] art. 69 (vigor 1900-01-01). Compulsory sanction per day of delay (from notification) at
most 5 % of the mean daily turnover of the year before the decision (`daysInYear` = 365 or 366). -/
def spcOk (turnover : Cents) (daysInYear : Nat) (perDay : Cents) : Bool :=
  decide (0 ≤ perDay ∧ perDay * daysInYear * 100 ≤ turnover * 5)

/-- Accrued compulsory sanction after `k` days of delay. -/
def spcAccrued (perDay : Cents) (k : Nat) : Int := perDay * k

/-- **No overall cap** (∀ positive daily amount, however admissible under `spcOk`): the accrued sanction grows strictly with every further
day of delay; art. 69 caps only the daily amount. -/
theorem spc_unbounded (perDay : Cents) (hp : 0 < perDay) (n : Nat) :
    spcAccrued perDay n < spcAccrued perDay (n + 1) := by
  unfold spcAccrued; push_cast; rw [Int.mul_add]; unfold Cents at *; omega

end Law.Acts.DL_66_2015.P013
