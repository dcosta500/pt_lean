import Law.Common
import Law.Prazos.Counting
import Law.Civil.GeralObrigacoes
import Law.Societario.CSC

/-!
# DL 357-C/2007 (regime jurídico das sociedades gestoras de mercado regulamentado, câmaras de compensação e
sistemas de liquidação / centralizados): selected articles of Títulos II-IV

## Articles formalized
* 8, 42, 45: minimum share capital (SGMR 500 000 €, SGCC 150 000 € or 7 000 000 € as contraparte central,
  settlement-system managers 150 000 €, central securities system managers 750 000 €), full payment at
  constitution, investment firms sent to the Regime das Empresas de Investimento; SGCC firm-name rule; exclusive
  object of the art. 45 companies.
* 9: qualified holding (≥ 10 % of capital or votes, or significant influence), the four exclusions of n.º 4,
  prior notice on acquisition and on crossing 10 %, 20 %, one third or 50 % (n.º 1, 6).
* 10: 60-day CMVM window, mandatory opposition on grounds, tacit approval.
* 11-A, 12: prior notice of decreases (20 %, one third, 50 %, cessation, loss of domínio), 15-day
  post-completion notices.
* 15: website disclosure of holdings at the art. 9 level and the > 2 % shareholder list by the fifth day before the AG.
* 17: 15-day notice of designation, 30-day opposition window, no exercise before its end, no invalidity.
* 21: two-month decision period, restart on complementary information, six-month cap, tacit refusal.
* 23, 25 n.º 4: lapse of the authorisation (6 / 12 months), and of the domínio authorisation.
* 24, 29: revocation grounds (CMVM discretion), dissolution, cancellation of registration, five-year publicity.
* 25 n.º 1: scope of the authorisation regime for domínio holdings (50 % of votes or dominant influence).
* 31: 15-day opposition window and the list of amendments to be communicated.
* 32-A: whistleblowing channel: 15-day reply on request, five-year retention, protection except false and in bad faith.
* 36: 15-day communication of the code of conduct, suspension sanction capped at six months.
* 40 n.º 3: legal reserve of at least 10 % of net profit up to the share capital.

## Modelling choices and readings
* These also refuse an act dated before the event that starts the period: `postCompletionTimely`
  (and `disposalTimely`, which uses it), `art17OppositionTimely`, `art31OppositionTimely`,
  `art32AReplyTimely` and `art36CommTimely`. `art17CommTimely` has only the end, since art. 17 n.º 2
  lets the company communicate the intention before the designation.
* Money in integer cents. Fractions of capital / votes as `held / total` pairs compared by cross-multiplication,
  so "um terço" is exact. The CVM arts. 16.º-A, 18.º, 20.º, 20.º-A, 21.º imputation is done by the caller:
  inputs are already-imputed counts.
* Day periods use `Law.Prazos.addC` with a counting predicate `c` supplied by the caller (the act does not say
  whether CPA business-day counting applies); month / year periods use `Law.Civil.GeralObrigacoes.addMonths`
  (CC art. 279 c)).
* 9 n.º 4: a) and c) speak of voting rights and are subtracted from votes only; b) and d) speak of shares and
  are subtracted from both capital and votes. c) applies only when the market maker's position "atinja ou
  ultrapasse 5 %" of votes.
* 15 b): "até ao quinto dia anterior" is read as the AG day number minus five (calendar days).
* 17 n.º 5: functions may start on the first day after the end of the 30-day window counted from the
  communication; without communication the window never runs (but n.º 6 keeps the acts valid).
* 21 n.º 2: "que não pode exceder seis meses" is read as an overall cap of six months from the original request.
* 40 n.º 3: the 10 % is rounded up ("não inferior") and capped by the gap to the share capital.
* Judgment facts (influência significativa, motivos objetivos, faltas graves, idoneidade ...) are `Bool` inputs.

## Findings
None.

## Notes (not findings)
* `silence_50pct_no_opposition_no_authorisation`: withdrawn as a finding. For an acquisition that
  reaches 50 % of the votes, the silence of the CMVM means no opposition (art. 10 n.º 6: «O pedido
  considera-se aprovado») and no authorisation (art. 21 n.º 3: «A pretensão considera-se recusada»).
  The two do not conflict, because the law adds one regime to the other: by art. 25 n.º 1 the
  chapter on authorisation «é ainda aplicável», and n.º 5 has a rule for whoever acquires «sem
  prévia autorização». With silence the authorisation is missing.

## Other theorems
* `marketMaker_cliff`: because the 9 n.º 4 c) exclusion only bites from 5 %, a holder who is qualified with a
  4 % market-making position can stop being qualified by increasing that position to 5 %.
* `capital_order`, `sgmr_reserve_dominates_csc`, `decrease_below_10_is_cessation_or_influence`,
  `art15_a_listed_in_b`, `start_after_designation`, `art21_capped`.

## Left out
Art. 12 n.º 2, 31 n.º 2 duty of the company "logo que" (no period); 24 n.º 3-5 and 29 n.º 5-6 (CMVM measures,
ESMA / host-state notices); 32-A n.º 1-4, 8 (content of the channel and analysis); 36 n.º 2-3 (content of the code).
Art. 36 n.º 1 has no alínea a) in the DB text (the list starts at b)).
-/

namespace Law.Acts.DL_357_C_2007.P007

open Law
open Law.Prazos (addC addC_ge)
open Law.Civil.GeralObrigacoes (addMonths addYears)

/-! ## Share capital: arts. 8, 42, 45 -/

/-- Kinds of company with a minimum capital in the act. -/
inductive Kind where
  | sgmr                 -- sociedade gestora de mercado regulamentado
  | sgcc                 -- câmara de compensação
  | sgccContraparte      -- câmara de compensação acting as contraparte central
  | sgLiquidacao         -- sistema de liquidação
  | sgCentralizado       -- sistema centralizado de valores mobiliários
  deriving DecidableEq, Repr

/-- Source: DL 357-C/2007 [corpo] art. 8 n.º 1 (vigor 2022-02-01). Minimum capital of an SGMR (cents).
Source: DL 357-C/2007 [corpo] art. 42 n.º 3 (vigor 2022-02-01). SGCC: 150 000 €, or 7 000 000 € as CCP.
Source: DL 357-C/2007 [corpo] art. 45 n.º 3 (vigor 2022-02-01). Settlement 150 000 €, central system 750 000 €. -/
def minCapital : Kind → Cents
  | .sgmr => 50000000
  | .sgcc => 15000000
  | .sgccContraparte => 700000000
  | .sgLiquidacao => 15000000
  | .sgCentralizado => 75000000

/-- Source: DL 357-C/2007 [corpo] art. 8 n.º 2 (vigor 2022-02-01). Capital requirement at constitution:
not below the minimum, and the minimum fully subscribed and paid up. Investment firms running an MTF/OTF are
sent to the Regime das Empresas de Investimento (n.º 4) and are outside this check (`none`). -/
def capitalOkAtConstitution (k : Kind) (investmentFirm : Bool) (capital subscribed paid : Cents) :
    Option Bool :=
  if investmentFirm then none
  else some (decide (minCapital k ≤ capital) && decide (minCapital k ≤ subscribed)
              && decide (minCapital k ≤ paid))

/-- Source: DL 357-C/2007 [corpo] art. 42 n.º 1 (vigor 2022-02-01). SGCC firm must include
«sociedade gestora de câmara de compensação» or «SGCC». -/
def sgccFirmOk (hasFullName hasAbbrev : Bool) : Bool := hasFullName || hasAbbrev

/-- Source: DL 357-C/2007 [corpo] art. 45 n.º 1 (vigor 2022-02-01). Object must be exclusively the management of a
settlement or central securities system, and (n.º 2) no regulated-market / MTF / OTF management. -/
def art45ObjectOk (exclusiveObject managesMarketOrMtf : Bool) : Bool := exclusiveObject && !managesMarketOrMtf

/-- Ordering of the floors across the act. -/
theorem capital_order :
    minCapital .sgcc = minCapital .sgLiquidacao ∧ minCapital .sgLiquidacao < minCapital .sgmr ∧
    minCapital .sgmr < minCapital .sgCentralizado ∧ minCapital .sgCentralizado < minCapital .sgccContraparte := by
  decide

/-! ## Qualified holdings: arts. 9, 10, 11-A, 12, 15 -/

/-- `held/total ≥ p/q`. -/
def reaches (held total p q : Nat) : Bool := decide (p * total ≤ q * held)

/-- Imputed position of a participant (after CVM arts. 20, 20-A, 21). -/
structure Position where
  capital : Nat
  capitalTotal : Nat
  votes : Nat
  votesTotal : Nat
  significantInfluence : Bool := false
  domination : Bool := false
  deriving Repr

/-- Positions that n.º 4 may exclude, with their conditions. -/
structure Exclusions where
  underwriting : Nat := 0          -- a) votes from tomada firme / colocação com garantia
  uwNotUsed : Bool := false
  uwSoldWithinYear : Bool := false
  settlement : Nat := 0            -- b) shares held only for short settlement cycle
  marketMaker : Nat := 0           -- c) market maker votes
  mmNoIntervention : Bool := false
  custody : Nat := 0               -- d) custodian shares
  custodyInstructionsOnly : Bool := false
  deriving Repr

/-- Source: DL 357-C/2007 [corpo] art. 9 n.º 4 (vigor 2022-02-01). Votes not counted: a) if not used and sold within a
year, b) always, c) if the market-maker position reaches 5 % and it does not intervene, d) if voting only on
written instructions (demonstrated to the CMVM). -/
def excludedVotes (p : Position) (e : Exclusions) : Nat :=
  (if e.uwNotUsed && e.uwSoldWithinYear then e.underwriting else 0) + e.settlement
  + (if e.mmNoIntervention && reaches e.marketMaker p.votesTotal 5 100 then e.marketMaker else 0)
  + (if e.custodyInstructionsOnly then e.custody else 0)

/-- Source: DL 357-C/2007 [corpo] art. 9 n.º 4 (vigor 2022-02-01). Shares not counted (b, d). -/
def excludedCapital (e : Exclusions) : Nat :=
  e.settlement + (if e.custodyInstructionsOnly then e.custody else 0)

/-- Position after the n.º 4 exclusions. -/
def counted (p : Position) (e : Exclusions) : Position :=
  { p with capital := p.capital - excludedCapital e, votes := p.votes - excludedVotes p e }

/-- Source: DL 357-C/2007 [corpo] art. 9 n.º 2 (vigor 2022-02-01). Qualified: ≥ 10 % of capital or votes, or
significant influence for another reason. -/
def qualified (p : Position) : Bool :=
  reaches p.capital p.capitalTotal 1 10 || reaches p.votes p.votesTotal 1 10 || p.significantInfluence

/-- Thresholds of art. 9 n.º 6: 10 %, 20 %, one third, 50 %. -/
def upThresholds : List (Nat × Nat) := [(1, 10), (1, 5), (1, 3), (1, 2)]

/-- Thresholds of art. 11-A n.º 1: 20 %, one third, 50 %. -/
def downThresholds : List (Nat × Nat) := [(1, 5), (1, 3), (1, 2)]

/-- `a` is below the threshold in capital or votes and `b` reaches it in the same measure. -/
def crossesUp (a b : Position) (t : Nat × Nat) : Bool :=
  (!reaches a.capital a.capitalTotal t.1 t.2 && reaches b.capital b.capitalTotal t.1 t.2) ||
  (!reaches a.votes a.votesTotal t.1 t.2 && reaches b.votes b.votesTotal t.1 t.2)

/-- Source: DL 357-C/2007 [corpo] art. 9 n.º 1 (vigor 2022-02-01). Prior notice to the CMVM required for a
planned operation from `before` to `after` (counted positions): acquiring a qualified holding (n.º 1), or
(n.º 6) raising one so that 10 %, 20 %, one third or 50 % is reached, or establishing domínio. -/
def priorNoticeUp (before after : Position) : Bool :=
  (!qualified before && qualified after) ||
  (qualified before && (upThresholds.any (crossesUp before after) || (!before.domination && after.domination)))

/-- Source: DL 357-C/2007 [corpo] art. 11-A n.º 1 (vigor 2010-05-27). Prior notice of a planned decrease: ceasing
to hold a qualified holding, falling below 20 %, one third or 50 %, or ceasing domínio. -/
def priorNoticeDown (before after : Position) : Bool :=
  qualified before &&
  ((!qualified after) || downThresholds.any (fun t => crossesUp after before t) ||
   (before.domination && !after.domination))

/-- Without a 10 % downward threshold, dropping below 10 % triggers notice only if the holding ceases to be
qualified; a holder kept qualified by significant influence may drop from 15 % to 8 % unannounced. -/
theorem decrease_below_10_is_cessation_or_influence :
    priorNoticeDown ⟨15, 100, 15, 100, true, false⟩ ⟨8, 100, 8, 100, true, false⟩ = false ∧
    priorNoticeUp ⟨8, 100, 8, 100, true, false⟩ ⟨15, 100, 15, 100, true, false⟩ = true := by
  decide

/-- Becoming qualified always requires prior notice. -/
theorem notice_on_becoming_qualified (a b : Position) (ha : qualified a = false) (hb : qualified b = true) :
    priorNoticeUp a b = true := by
  simp [priorNoticeUp, ha, hb]

/-- 9 n.º 4 c) cliff: 7 % own votes + 4 % market making counts 11 % (qualified); raising market making to 5 %
removes it entirely, leaving 7 % (not qualified). -/
theorem marketMaker_cliff :
    let mm4 : Exclusions := { marketMaker := 4, mmNoIntervention := true }
    let mm5 : Exclusions := { marketMaker := 5, mmNoIntervention := true }
    qualified (counted ⟨0, 100, 11, 100, false, false⟩ mm4) = true ∧
    qualified (counted ⟨0, 100, 12, 100, false, false⟩ mm5) = false := by
  decide

/-- Outcome of the CMVM assessment. -/
inductive Assessment where
  | pending | opposed | approved
  deriving DecidableEq, Repr

/-- Source: DL 357-C/2007 [corpo] art. 10 n.º 4 (vigor 2022-02-01). The CMVM rules within 60 days of receiving the
complete notice; it must oppose when there are objective grounds (n.º 5); the request is approved unless a
written opposition is made within that period (n.º 6). `today`, `received`, `opposedOn` are day numbers. -/
def art10Outcome (c : Nat → Bool) (received today : Nat) (opposedOn : Option Nat) : Assessment :=
  match opposedOn with
  | some d => if d ≤ addC c received 60 then .opposed
              else if addC c received 60 < today then .approved else .pending
  | none => if addC c received 60 < today then .approved else .pending

/-- Source: DL 357-C/2007 [corpo] art. 10 n.º 5 (vigor 2022-02-01). Opposition is mandatory with objective,
grounded reasons that sound and prudent management is not assured. -/
def art10MustOppose (objectiveGrounds : Bool) : Bool := objectiveGrounds

/-- Source: DL 357-C/2007 [corpo] art. 12 n.º 1 (vigor 2010-05-27). Acts completing an acquisition / increase
subject to prior notice are communicated within 15 days. Same period for disposals (art. 11-A n.º 2). -/
def postCompletionTimely (c : Nat → Bool) (actDay commDay : Nat) : Bool :=
  decide (actDay ≤ commDay ∧ commDay ≤ addC c actDay 15)

/-- Source: DL 357-C/2007 [corpo] art. 11-A n.º 2 (vigor 2010-05-27). Disposal / decrease completed: 15 days. -/
def disposalTimely (c : Nat → Bool) (actDay commDay : Nat) : Bool := postCompletionTimely c actDay commDay

/-- Source: DL 357-C/2007 [corpo] art. 15 a) (vigor 2022-02-01). Holdings at or above the art. 9 level, measured on
voting capital or total capital, are published on the website. -/
def art15aDisclose (p : Position) : Bool := qualified p

/-- Source: DL 357-C/2007 [corpo] art. 15 b) (vigor 2022-02-01). Shareholder enters the pre-AG list when holding more
than 2 % of voting capital or of total capital (`votes` here = shares with voting rights). -/
def art15bListed (p : Position) : Bool :=
  decide (2 * p.votesTotal < 100 * p.votes) || decide (2 * p.capitalTotal < 100 * p.capital)

/-- Source: DL 357-C/2007 [corpo] art. 15 b) (vigor 2022-02-01). Last day to publish the list: fifth day before
the AG (day numbers). -/
def art15bLastDay (agDay : Nat) : Nat := agDay - 5

/-- Every holding disclosed under a) on the 10 % ground is also in the b) list. -/
theorem art15_a_listed_in_b (p : Position) (hT : 0 < p.votesTotal)
    (h : reaches p.votes p.votesTotal 1 10 = true) : art15bListed p = true := by
  simp [reaches, art15bListed] at *
  omega

/-! ## Members of the boards: art. 17 -/

/-- Source: DL 357-C/2007 [corpo] art. 17 n.º 1 (vigor 2022-02-01). Designation communicated within 15 days. -/
def art17CommTimely (c : Nat → Bool) (designation comm : Nat) : Bool := decide (comm ≤ addC c designation 15)

/-- Source: DL 357-C/2007 [corpo] art. 17 n.º 3 (vigor 2022-02-01). Opposition (lack of idoneidade, qualification
or availability) is timely within 30 days of receipt of the identification. -/
def art17OppositionTimely (c : Nat → Bool) (comm opp : Nat) (groundsAlleged : Bool) : Bool :=
  groundsAlleged && decide (comm ≤ opp ∧ opp ≤ addC c comm 30)

/-- Source: DL 357-C/2007 [corpo] art. 17 n.º 5 (vigor 2022-02-01). Functions may be exercised on `day` only after
the 30-day window has run and no timely opposition was made; without communication the window never runs. -/
def art17MayExercise (c : Nat → Bool) (comm : Option Nat) (opposedTimely : Bool) (day : Nat) : Bool :=
  match comm with
  | some s => !opposedTimely && decide (addC c s 30 < day)
  | none => false

/-- Source: DL 357-C/2007 [corpo] art. 17 n.º 6 (vigor 2022-02-01). Acts are valid even without communication or
when performed before the window ends. -/
def art17ActsValid (_communicated _earlyExercise : Bool) : Bool := true

/-- A member can never lawfully act earlier than 31 days after the communication. -/
theorem start_after_designation (c : Nat → Bool) (s day : Nat) (o : Bool)
    (h : art17MayExercise c (some s) o day = true) : s + 30 < day := by
  simp [art17MayExercise] at h
  have := addC_ge c s 30
  omega

/-! ## Authorisation procedure: arts. 21, 23, 25 -/

/-- Earlier of two dates. -/
def dmin (a b : Date) : Date := if a ≤ b then a else b

/-- Source: DL 357-C/2007 [corpo] art. 21 n.º 1 (vigor 2022-02-01). Decision deadline: two months from the request,
or (n.º 2) from the receipt of complementary information, never beyond six months from the request. -/
def art21Deadline (request : Date) (infoReceived : Option Date) : Date :=
  match infoReceived with
  | none => addMonths request 2
  | some i => dmin (addMonths i 2) (addMonths request 6)

inductive AuthStatus where
  | pending | granted | refused
  deriving DecidableEq, Repr

/-- Source: DL 357-C/2007 [corpo] art. 21 n.º 3 (vigor 2022-02-01). Tacitly refused if no authorisation is notified
by the deadline. `notified` is the notification date of an authorisation, if any. -/
def art21Status (request : Date) (infoReceived : Option Date) (notified : Option Date) (today : Date) :
    AuthStatus :=
  let dl := art21Deadline request infoReceived
  match notified with
  | some n => if n ≤ dl then .granted else .refused
  | none => if dl < today then .refused else .pending

theorem art21_capped (r i : Date) : (art21Deadline r (some i)).key ≤ (addMonths r 6).key := by
  simp only [art21Deadline, dmin]
  split
  · assumption
  · exact Nat.le_refl _

/-- `deadline` passed by `now` without the event having occurred on or before it. -/
def missed (deadline now : Date) (ev : Option Date) : Bool :=
  decide (deadline < now) && !(ev.any (fun d => decide (d ≤ deadline)))

/-- Source: DL 357-C/2007 [corpo] art. 23 (vigor 1900-01-01). Lapse of the authorisation: a) express waiver; b) not
constituted within 6 months or not active within 12 months; c) dissolution; d) market not active in 12 months. -/
def art23Lapsed (auth now : Date) (waived dissolved : Bool)
    (constituted companyStart marketStart : Option Date) : Bool :=
  waived || missed (addMonths auth 6) now constituted || missed (addMonths auth 12) now companyStart
  || dissolved || missed (addMonths auth 12) now marketStart

/-- Source: DL 357-C/2007 [corpo] art. 25 n.º 1 (vigor 2022-02-01). The authorisation regime applies to whoever
plans to reach or exceed 50 % of the votes of an SGMR, or to exercise dominant influence. -/
def art25Applies (after : Position) (dominantInfluence : Bool) : Bool :=
  reaches after.votes after.votesTotal 1 2 || dominantInfluence

/-- Source: DL 357-C/2007 [corpo] art. 25 n.º 4 (vigor 2022-02-01). Lapse when resolutions / acts do not take place
within 6 months, or execution within 12 months, of the authorisation. -/
def art25Lapsed (auth now : Date) (acts execution : Option Date) : Bool :=
  missed (addMonths auth 6) now acts || missed (addMonths auth 12) now execution

/-- Same 50 % acquisition, CMVM silent throughout: the holding is not opposed (art. 10 n.º 6) and
the authorisation is refused (art. 21 n.º 3, applied by art. 25 n.º 1). Not a conflict: the
acquisition needs both, and art. 25 n.º 5 says what happens without the authorisation. -/
theorem silence_50pct_no_opposition_no_authorisation :
    let before : Position := ⟨40, 100, 40, 100, false, false⟩
    let after : Position := ⟨50, 100, 50, 100, false, false⟩
    let c : Nat → Bool := fun _ => true
    let req : Date := ⟨2025, 1, 6⟩
    let today : Date := ⟨2025, 9, 1⟩
    priorNoticeUp before after = true ∧ art25Applies after false = true ∧
    art10Outcome c req.toDays today.toDays none = .approved ∧
    art21Status req none none today = .refused := by
  decide

/-! ## Revocation and cancellation: arts. 24, 29 -/

/-- Grounds of art. 24 n.º 1 (h revoked). -/
structure RevocationGrounds where
  falseInformation : Bool := false   -- a)
  activityNotObject : Bool := false  -- b)
  ceasedActivity : Bool := false     -- c)
  financialInadequacy : Bool := false -- d)
  requirementLost : Bool := false    -- e)
  seriousFaults : Bool := false      -- f)
  breachOfRules : Bool := false      -- g)
  marketExtinct : Bool := false      -- i)

/-- Source: DL 357-C/2007 [corpo] art. 24 n.º 1 (vigor 2022-02-01). The CMVM *may* revoke iff some ground holds;
the decision itself is discretionary (`cmvmDecides`). -/
def art24Revoked (g : RevocationGrounds) (cmvmDecides : Bool) : Bool :=
  cmvmDecides && (g.falseInformation || g.activityNotObject || g.ceasedActivity || g.financialInadequacy
    || g.requirementLost || g.seriousFaults || g.breachOfRules || g.marketExtinct)

/-- Source: DL 357-C/2007 [corpo] art. 24 n.º 2 (vigor 2022-02-01). Revocation entails dissolution and
liquidation; and (n.º 4) on appeal suspension is presumed gravely harmful to the public interest. -/
def art24Dissolution (revoked : Bool) : Bool := revoked

/-- Source: DL 357-C/2007 [corpo] art. 29 n.º 2 (vigor 2022-02-01). Registration cancelled on revocation.
Source: DL 357-C/2007 [corpo] art. 29 n.º 7 (vigor 2022-02-01). Cancellation publicised for five years:
returns whether it must still be shown on `today`. -/
def art29Publicised (cancelled today : Date) : Bool :=
  decide (cancelled ≤ today) && decide (today ≤ addYears cancelled 5)

/-! ## Amendments, whistleblowing, code of conduct: arts. 31, 32-A, 36 -/

/-- Source: DL 357-C/2007 [corpo] art. 31 n.º 1 (vigor 2022-02-01). Merger, demerger, dissolution and capital
reduction projects: CMVM opposition timely within 15 days of the communication. -/
def art31OppositionTimely (c : Nat → Bool) (comm opp : Nat) : Bool :=
  decide (comm ≤ opp ∧ opp ≤ addC c comm 15)

/-- Amendments of the articles of association. -/
inductive Amendment where
  | object | firm | seat | shareClasses | voteCountLimits | boardStructure | boardPowerLimits | other
  deriving DecidableEq, Repr

/-- Source: DL 357-C/2007 [corpo] art. 31 n.º 2 (vigor 2022-02-01). Amendments that must be communicated. -/
def art31MustCommunicate : Amendment → Bool
  | .other => false
  | _ => true

/-- Source: DL 357-C/2007 [corpo] art. 32-A n.º 5 (vigor 2022-02-01). Result communicated to the whistleblower,
if requested, within 15 days of the end of the analysis. -/
def art32AReplyTimely (c : Nat → Bool) (requested : Bool) (concluded reply : Nat) : Bool :=
  !requested || decide (concluded ≤ reply ∧ reply ≤ addC c concluded 15)

/-- Source: DL 357-C/2007 [corpo] art. 32-A n.º 6 (vigor 2022-02-01). Retention for five years from receipt or
from the last analysis, whichever is later. -/
def art32ARetainUntil (received : Date) (lastAnalysis : Option Date) : Date :=
  let base := match lastAnalysis with
    | some a => if received ≤ a then a else received
    | none => received
  addYears base 5

/-- Source: DL 357-C/2007 [corpo] art. 32-A n.º 7 (vigor 2022-02-01). The report alone may ground proceedings
against its author only if false and made in bad faith. -/
def art32AProceedingsAllowed (falseReport badFaith : Bool) : Bool := falseReport && badFaith

/-- Source: DL 357-C/2007 [corpo] art. 36 n.º 4 (vigor 2022-02-01). Code of conduct and amendments communicated
within 15 days of approval. -/
def art36CommTimely (c : Nat → Bool) (approval comm : Nat) : Bool :=
  decide (approval ≤ comm ∧ comm ≤ addC c approval 15)

/-- Disciplinary sanctions named by the code. -/
inductive Sanction where
  | warning | suspension (months : Nat) | exclusion | other
  deriving DecidableEq, Repr

/-- Source: DL 357-C/2007 [corpo] art. 36 n.º 2 e) (vigor 2022-02-01). Suspension may not exceed six months. -/
def art36SanctionOk : Sanction → Bool
  | .suspension m => decide (m ≤ 6)
  | _ => true

/-! ## Legal reserve: art. 40 n.º 3 -/

/-- Source: DL 357-C/2007 [corpo] art. 40 n.º 3 (vigor 2025-12-28). Annual allocation to the legal reserve of an
SGMR: at least 10 % of net profit (rounded up), until the reserve equals the share capital. -/
def sgmrReserveStep (capital profit reserve : Nat) : Nat :=
  reserve + min (capital - reserve) ((profit + 9) / 10)

theorem sgmr_reserve_le_capital (C P r : Nat) (h : r ≤ C) : sgmrReserveStep C P r ≤ C := by
  unfold sgmrReserveStep; omega

/-- Art. 40 n.º 3 is at least as demanding as CSC art. 295.º n.º 1 each year (10 % vs 5 %, target the whole
capital vs one fifth). -/
theorem sgmr_reserve_dominates_csc (C P r : Nat) :
    Law.Societario.CSC.reserveStep (Law.Societario.CSC.saTarget C) P r ≤ sgmrReserveStep C P r := by
  unfold Law.Societario.CSC.reserveStep Law.Societario.CSC.saTarget Law.Societario.CSC.twentieth
    sgmrReserveStep
  omega

end Law.Acts.DL_357_C_2007.P007
