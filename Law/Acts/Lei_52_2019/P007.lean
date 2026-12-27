import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 52/2019 (regime do exercício de funções por titulares de cargos políticos e altos cargos públicos)
# arts. 3, 8, 9, 10, 11, 13, 14, 16, 17, 18, 18-A, 25

## Articles formalized
* art. 3 — who is a holder of a high public office (n.º 1 a)-f)) and who is only equated to one for the
  declarative duties (n.º 2 a)-b)).
* art. 8 — prior-activity impediment: a stake or seat held in the three years before investiture bars the
  holder from the procedures of n.º 1 a)-c); extension to arts. 4 and 5 holders acting in administrative
  matters (n.º 2).
* art. 9 — arbitrator/expert bar (n.º 1); the procurement impediment with its thresholds (> 10 % or
  > 50 000 €), family aggregation, spouses, territorial scope (n.ºs 2-6); partial liquidation (n.º 8);
  publicity of contracts with relatives and small-stake companies (n.ºs 9-10).
* art. 10 — three-year cooling-off periods after leaving office (n.ºs 1-5) with their exceptions.
* art. 11 — sanctions for arts. 6 n.º 2, 7 n.º 2, 8, 9, 10; inhibition 3-5 years; competent body; standing.
* art. 13 — unified declaration: 60-day deadline, who must file, the 50-minimum-wage threshold of n.º 2 b),
  the register-of-interests exemption of equated holders (n.º 4).
* art. 14 — update deadlines (60 / 30 days), the 50-minimum-wage trigger, final declaration three years
  after leaving, prior notification at least 30 days before.
* art. 16 — gifts (> 150 € must be presented; cumulative rule; gifts to public entities) and invitations
  (≤ 150 € from private entities under conditions).
* art. 17 — which elements of the declaration are public, published, consultable on request, or barred;
  suspension pending opposition.
* art. 18 — notification and the 30-day cure period; sanctions after failure; inhibition 1-5 years.
* art. 18-A — prison frames (up to 3 years; 1 to 5 years), the fine alternative (up to 360 days), and the
  80 % special IRS rate on unjustified increases above 50 minimum wages.
* art. 25 — transitional rules: paper filing at the Tribunal Constitucional, temporal scope, 60 days after
  the platform starts, 120 days for codes of conduct.

## Modelling choices and readings
* Percentages in milli-percent (`Rate`), money in cents; the minimum wage (`smn`) is a parameter.
* Periods in days (arts. 13, 14 n.ºs 1-2, 18 n.º 1, 25 n.ºs 3 and 6) are consecutive days, and an
  end on a Sunday or holiday passes to the next working day (Código Civil arts. 279 b), e) and 296,
  which apply for lack of a rule in this law): `Law.Prazos.fimDoPrazo`. Other reading: only art. 18
  n.º 1 says "30 dias consecutivos", so the other periods would be in working days.
* The final declaration of art. 14 n.º 4 passes too: the law calls the three years a «prazo» (arts.
  14 n.º 5 and 18-A n.º 3). Other reading: «três anos após o fim» is a date, which does not pass.
* Not passed: the three years of arts. 8 and 10, which are durations; and the 30 days of art. 14
  n.º 5, counted back from the end of the three years, before any passing.
* Three years are 36 months (`Law.Prazos.addMonths`, counted back with `mesesAntes`): from a 29
  February they end on 28 February. The last day is within them.
* Art. 8 n.º 1: the tie has a first and a last day (`none`: still held). It counts if it began
  before the day of investiture and did not end before the day three years earlier.
* Art. 10 n.º 1: the three situations all concern companies of the directly supervised sector. The
  other reading, where a direct intervention bars in any sector, is `privateCompanyBarredAnySector`.
* Art. 16 n.º 2: "várias ofertas de bens materiais" are at least two, and services count only under
  n.º 1. Once the earlier material goods add up to 150 €, the next one is presented.
* Art. 17 n.ºs 7, 8 and 10: an opposition under n.º 8 suspends only income and assets; one under
  n.º 7 suspends the element it is directed at. Other reading: n.º 8 also reaches the memberships
  of art. 13 n.º 2 f), consulted on the same request (n.º 5).
* Art. 18 n.º 1 "no prazo de 30 dias consecutivos ao termo do prazo de entrega" is read as: the cure
  period ends 30 days after the end of the original filing deadline (`cureDeadline`); the
  alternative reading (30 days from the notification) is `cureDeadlineFromNotice`. With a notice
  given after the filing deadline the second ends later, unless both ends pass to the same working
  day (`cure_readings_differ`).
* Art. 18 n.ºs 2-3: nothing is missing without a notice, nor before the last day of the cure
  period has passed. Who filed late, but by the day of the notice, is not missing: the duty broken
  is "após a notificação". A declaration still incomplete or incorrect counts as not filed (n.º 1
  treats the three alike); other reading: "não apresentar" reaches only who files nothing.
* Judgment calls ("suscetíveis de gerar dúvidas", "socialmente adequada", "motivo atendível",
  "intervenção direta") are inputs.

## Findings
None.

## Observations that are not findings
* Art. 9 n.º 2/3 use "superior a 10 %" / "superior a 50 000 €" and n.º 10 uses "inferior a 10 % ou de valor
  inferior a 50 000 €": a stake of exactly 10 % worth exactly 50 000 € falls under neither the impediment nor
  the publicity duty (`boundary_stake_in_neither`), and a small-percentage high-value stake falls under both
  (`stake_in_both`). Measure-zero boundary / harmless overlap: note only.
* Art. 9 n.º 8 lets the holder liquidate only "a parcela que exceda o montante de 10 % ou de 50 000 €";
  reducing the stake to exactly 10 % leaves the impediment in place if its value is still above 50 000 €
  (`partial_liquidation_to_ten_pct_may_not_cure`). The right is a means (n.º 7 "de forma a assegurar"), so
  this is only a note.
* Art. 9 n.º 1 (arbitrator/expert) is not listed in art. 11 n.ºs 1-2 (`art9_n1_no_art11_sanction`); art. 12
  (read from the DB) makes acts violating arts. 8 and 9 null, so the infraction is not unsanctioned.
* Art. 13 n.º 2 b) "carteiras de títulos, contas bancárias a prazo, aplicações financeiras equivalentes e desde
  que superior a 50 salários mínimos, contas bancárias à ordem e direitos de crédito": the threshold can attach
  to the items before or after it; art. 17 n.º 3 e) attaches it to "contas bancárias à ordem e direitos de
  crédito". Both readings are encoded; they differ (`deposit_threshold_readings_differ`). Note only.
* Art. 16 n.º 1 requires presentation above 150 € ("superior"), but n.º 2 triggers on gifts that
  "perfaçam" (reach) 150 €: one 150 € gift needs no presentation while two 75 € gifts of material
  goods trigger the communication duty (`gift_single_vs_cumulative_boundary`). Boundary slip, note
  only.
* Art. 18 n.º 1: with a notice given after the end of the period of the letter (`cureDeadline`),
  filing right after the notice does not avoid the loss of mandate (`late_notice_readings_differ`).
  It depends on that reading.
* Art. 18-A: non-filing of the final three-year declaration (n.º 2 a), 1-5 years) is punished more severely
  than non-filing of the initial declaration (n.º 1, up to 3 years) (`final_nonfiling_harsher`); a policy
  choice, not a finding.
* Art. 18-A n.º 4 is a cliff: just above 50 minimum wages the whole increase is taxed at 80 %
  (`special_rate_cliff`). The text applies the rate to the increase as a whole.

## Left out
Art. 13 n.ºs 2-3, 5-6 and art. 17 n.ºs 11-13 beyond the field classification (content lists,
communications, civil/criminal liability by reference); art. 16 n.º 9 (reference to the crime of undue
advantage); art. 25 n.º 4-5 (notice publication, interim register at the AR).
-/

namespace Law.Acts.Lei_52_2019.P007

open Law
open Law.Prazos (addMonths mesesAntes fimDoPrazo emFalta passaFim)

/-! ## Art. 3 — high public offices -/

/-- Source: Lei 52/2019 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Kinds of office relevant to art. 3. -/
inductive Role
  /-- n.º 1 a): public manager / board member of a public-capital SA (`executive` = exercises executive functions) -/
  | publicManager (executive : Bool)
  /-- n.º 1 b): management body of a State-participated company (`designatedByState`) -/
  | participatedCompanyManager (designatedByState : Bool)
  /-- n.º 1 c): management body of a regional or local public-sector company -/
  | regionalLocalSectorManager
  /-- n.º 1 d): governing body of a public institute -/
  | publicInstituteDirector
  /-- n.º 1 e): board of an independent administrative entity -/
  | regulatorBoardMember
  /-- n.º 1 f): superior direction post (grade 1, 2, or equated, given as 1/2) -/
  | superiorDirector (grade : Nat)
  /-- n.º 1 f): top head of municipal services / municipalized services -/
  | municipalServicesHead
  /-- n.º 2 a): chief of staff of a member of the national or regional governments -/
  | governmentChiefOfStaff
  /-- n.º 2 b): representative/consultant mandated by a government in a concession/disposal of public assets -/
  | assetDisposalRepresentative
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 52/2019 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Holders of high public offices (a)-f)). -/
def isHighOffice : Role → Bool
  | .publicManager e => e
  | .participatedCompanyManager d => d
  | .regionalLocalSectorManager => true
  | .publicInstituteDirector => true
  | .regulatorBoardMember => true
  | .superiorDirector g => g == 1 || g == 2
  | .municipalServicesHead => true
  | _ => false

/-- Source: Lei 52/2019 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Equated to high offices, for the declarative duties only. -/
def isEquatedHighOffice : Role → Bool
  | .governmentChiefOfStaff => true
  | .assetDisposalRepresentative => true
  | _ => false

/-- Source: Lei 52/2019 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Subject to the declarative duties as (equated) high office. -/
def highOfficeDeclarant (r : Role) : Bool := isHighOffice r || isEquatedHighOffice r

/-- The two lists are disjoint: an equated holder is never a high-office holder for the impediment rules. -/
theorem equated_not_high (r : Role) : isEquatedHighOffice r = true → isHighOffice r = false := by
  cases r <;> simp [isEquatedHighOffice, isHighOffice]

/-- A non-executive board member of a public-capital SA is not covered (n.º 1 a) "que exerçam funções executivas"). -/
theorem nonexecutive_not_covered : highOfficeDeclarant (.publicManager false) = false := rfl

/-! ## Art. 8 — prior activities -/

/-- Source: Lei 52/2019 [decreto] art. 8 n.º 1 (vigor 1900-01-01). A tie (art. 9 stake, or seat in a
for-profit legal person) held from `first` to `last` (`none`: still held) counts if it touches the
"três anos anteriores à data da investidura". -/
def priorTieRelevant (investiture first : Date) (last : Option Date) : Bool :=
  decide (first < investiture) && last.all fun e => decide (mesesAntes investiture 36 ≤ e)

/-- Investiture on 10 March 2026: a stake held until that day, still held, sold the day before, sold
more than three years before, and acquired on that day. -/
example : [some ⟨2026, 3, 10⟩, none, some ⟨2026, 3, 9⟩, some ⟨2023, 3, 9⟩].map
      (priorTieRelevant ⟨2026, 3, 10⟩ ⟨2020, 1, 1⟩) = [true, true, true, false] ∧
    priorTieRelevant ⟨2026, 3, 10⟩ ⟨2026, 3, 10⟩ none = false := by decide

/-- Source: Lei 52/2019 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Procedures of n.º 1 involving the tied entity. -/
inductive Art8Procedure
  /-- a) public procurement of goods/services in which the entity is a bidder -/
  | procurementAsBidder
  /-- b) execution of a contract concluded with the entity -/
  | contractExecution
  /-- c) other administrative procedure / legal transaction with the entity as addressee;
      `raisesDoubts` = "suscetíveis de gerar dúvidas sobre a isenção ou retidão" -/
  | otherAddressee (raisesDoubts : Bool)
  | unrelated

/-- Source: Lei 52/2019 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Whether the procedure is one covered by a)-c). -/
def art8Covered : Art8Procedure → Bool
  | .procurementAsBidder => true
  | .contractExecution => true
  | .otherAddressee d => d
  | .unrelated => false

/-- Source: Lei 52/2019 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Who the impediment binds: political / high office (n.º 1), or arts. 4-5 holders only when acting in administrative matters (n.º 2). -/
inductive Art8Subject
  | politicalOrHighOffice
  | art4or5Holder (administrativeMatter : Bool)
  | other

/-- Source: Lei 52/2019 [decreto] art. 8 n.º 1 (vigor 1900-01-01). The holder may not intervene. -/
def art8Barred (s : Art8Subject) (investiture first : Date) (last : Option Date)
    (p : Art8Procedure) : Bool :=
  let bound := match s with
    | .politicalOrHighOffice => true
    | .art4or5Holder a => a
    | .other => false
  bound && priorTieRelevant investiture first last && art8Covered p

/-- A tie ended more than three years before investiture never bars. -/
theorem old_tie_never_bars (s : Art8Subject) (inv first last : Date) (p : Art8Procedure)
    (h : last < mesesAntes inv 36) : art8Barred s inv first (some last) p = false := by
  have : ¬ mesesAntes inv 36 ≤ last := by
    show ¬ (mesesAntes inv 36).key ≤ last.key
    exact Nat.not_le.mpr h
  simp [art8Barred, priorTieRelevant, this]

/-! ## Art. 9 — impediments -/

/-- Source: Lei 52/2019 [decreto] art. 9 n.º 1 (vigor 1900-01-01). No political/high-office holder may act as arbitrator or expert (paid or not) where the State or a public legal person is a party. -/
def arbitratorBarred (politicalOrHigh publicPartyInvolved : Bool) : Bool :=
  politicalOrHigh && publicPartyInvolved

/-- Source: Lei 52/2019 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Thresholds: more than 10 % of the share capital, or a stake worth more than 50 000 €. -/
def pctThreshold : Rate := 10000
/-- Source: Lei 52/2019 [decreto] art. 9 n.º 2 (vigor 1900-01-01). 50 000 € in cents. -/
def valueThreshold : Cents := 5000000

/-- Source: Lei 52/2019 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Stake held by the holder alone or jointly with spouse, unido de facto, ascendants, descendants and collaterals to the 2nd degree. -/
structure Stake where
  pct : Rate
  value : Cents

/-- Source: Lei 52/2019 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Stake above 10 % or worth above 50 000 €. -/
def significant (s : Stake) : Bool := decide (s.pct > pctThreshold) || decide (s.value > valueThreshold)

/-- Source: Lei 52/2019 [decreto] art. 9 n.º 2 (vigor 1900-01-01). The company is caught: the holder manages it, or the (aggregated) stake is significant. -/
def companyCaught (holderManages : Bool) (s : Stake) : Bool := holderManages || significant s

/-- Source: Lei 52/2019 [decreto] art. 9 n.º 5 (vigor 1900-01-01). Scope of the office. -/
inductive Scope | national | regionalLocal | localExecutive
  deriving DecidableEq

/-- Source: Lei 52/2019 [decreto] art. 9 n.º 6 (vigor 1900-01-01). Relation of the contracting entity to the holder's office. -/
inductive Procurer
  /-- the regional/local legal person of whose bodies the holder is a member -/
  | ownEntity
  /-- n.º 6 a) parish within the municipality -/
  | parishInMunicipality
  /-- n.º 6 b) municipality containing the parish -/
  | municipalityOfParish
  /-- n.º 6 c) supramunicipal entity the municipality belongs to -/
  | supramunicipal
  /-- n.º 6 d) the local business sector entity -/
  | localBusinessSector
  | other
  deriving DecidableEq

/-- Source: Lei 52/2019 [decreto] art. 9 n.º 6 (vigor 1900-01-01). Whether a procurement by `p` is within the impediment for an office of scope `sc` (n.º 2 national: all; n.º 5 regional/local: own entity; n.º 6 local executive: also a)-d)). -/
def procurerInScope : Scope → Procurer → Bool
  | .national, _ => true
  | .regionalLocal, p => p == .ownEntity
  | .localExecutive, p => p != .other

/-- Source: Lei 52/2019 [decreto] art. 9 n.º 2 (vigor 1900-01-01). The holder (or caught company) may not take part in, nor advise on, the procurement procedure. -/
def procurementBarred (sc : Scope) (p : Procurer) (holderSelf holderManages : Bool) (s : Stake) : Bool :=
  procurerInScope sc p && (holderSelf || companyCaught holderManages s)

/-- Source: Lei 52/2019 [decreto] art. 9 n.º 4 (vigor 1900-01-01). Spouse or unido de facto of a
member of the bodies of the legal person that launches the procedure. The exception "não se
encontrem separados de pessoas e bens" is only the spouse's: for a unido de facto, `separated` is
`false`. -/
def spouseBarred (separated : Bool) (launchedByPartnersEntity : Bool) : Bool :=
  !separated && launchedByPartnersEntity

/-- Source: Lei 52/2019 [decreto] art. 9 n.º 8 (vigor 1900-01-01). Partial liquidation: only the part above 10 % (in percentage terms). -/
def liquidateExcessPct (s : Stake) : Stake :=
  if s.pct > pctThreshold then { s with pct := pctThreshold } else s

/-- Source: Lei 52/2019 [decreto] art. 9 n.º 10 (vigor 1900-01-01). Small stake: below 10 % or worth below 50 000 € (triggers the publicity duty of n.º 9). -/
def smallStake (s : Stake) : Bool := decide (s.pct < pctThreshold) || decide (s.value < valueThreshold)

/-- Source: Lei 52/2019 [decreto] art. 9 n.º 9 (vigor 1900-01-01). Counterparty of a contract with the holder's public legal person. -/
inductive Counterparty
  /-- a) ascendant / descendant in any degree -/
  | ascendantOrDescendant
  /-- b) spouse separated de pessoas e bens -/
  | separatedSpouse
  /-- c) unido de facto -/
  | unidoDeFacto
  /-- n.º 10: company majority-controlled by a person in a)-c) -/
  | companyControlledByRelative
  /-- n.º 10: company in which the holder (with spouse/partner) holds the given stake -/
  | holderCompany (s : Stake)
  | other

/-- Source: Lei 52/2019 [decreto] art. 9 n.º 10 (vigor 1900-01-01). Contract must be annotated and published on the public-contracts portal. -/
def mustPublishContract : Counterparty → Bool
  | .ascendantOrDescendant => true
  | .separatedSpouse => true
  | .unidoDeFacto => true
  | .companyControlledByRelative => true
  | .holderCompany s => (decide (0 < s.pct) || decide (0 < s.value)) && smallStake s
  | .other => false

/-- A company with no stake of the holder is not one "em cujo capital" the holder has one. A stake
of 40 000 euros in a large company, below 0,001 %, is one, though its `pct` is 0. -/
example : mustPublishContract (.holderCompany ⟨0, 0⟩) = false ∧
    mustPublishContract (.holderCompany ⟨0, 4000000⟩) = true ∧
    mustPublishContract (.holderCompany ⟨5000, 100000⟩) = true := by decide

theorem boundary_stake_in_neither :
    significant ⟨10000, 5000000⟩ = false ∧ smallStake ⟨10000, 5000000⟩ = false := by decide

theorem stake_in_both : significant ⟨5000, 10000000⟩ = true ∧ smallStake ⟨5000, 10000000⟩ = true := by decide

theorem partial_liquidation_to_ten_pct_may_not_cure :
    significant (liquidateExcessPct ⟨20000, 10000000⟩) = true := by decide

/-- Liquidating the excess in percentage cures the impediment exactly when the value is at most 50 000 €. -/
theorem partial_liquidation_cures_iff (s : Stake) (h : s.pct > pctThreshold) :
    significant (liquidateExcessPct s) = false ↔ s.value ≤ valueThreshold := by
  unfold liquidateExcessPct significant; rw [if_pos h]; simp [pctThreshold]

/-! ## Art. 10 — after leaving office -/

/-- Source: Lei 52/2019 [decreto] art. 10 n.º 1 (vigor 2024-02-21). Within the three years counted
from `start`, the last day included. -/
def withinThreeYears (start t : Date) : Bool :=
  decide (start ≤ t) && decide (t ≤ addMonths start 36)

/-- The three years after a cessation on 10 March 2024 include 10 March 2027, and not the 11th. -/
example : withinThreeYears ⟨2024, 3, 10⟩ ⟨2027, 3, 10⟩ = true ∧
    withinThreeYears ⟨2024, 3, 10⟩ ⟨2027, 3, 11⟩ = false := by decide

/-- Source: Lei 52/2019 [decreto] art. 10 n.º 1 (vigor 2024-02-21). Facts about a private company and the former executive political office holder. -/
structure PrivateCompanyFacts where
  inDirectlySupervisedSector : Bool
  privatizedDuringMandate : Bool
  incentivesDuringMandate : Bool
  directIntervention : Bool
  /-- n.º 2: return to the company/activity held at investiture -/
  returnToPrior : Bool

/-- Source: Lei 52/2019 [decreto] art. 10 n.º 1 (vigor 2024-02-21). Functions in the company
(directly or via a participated entity) barred for three years after cessation, unless it is a
return (n.º 2). The three situations all concern the directly supervised sector. -/
def privateCompanyBarred (executivePolitical : Bool) (cessation t : Date)
    (f : PrivateCompanyFacts) : Bool :=
  executivePolitical && withinThreeYears cessation t && !f.returnToPrior &&
  f.inDirectlySupervisedSector &&
  (f.privatizedDuringMandate || f.incentivesDuringMandate || f.directIntervention)

/-- Source: Lei 52/2019 [decreto] art. 10 n.º 1 (vigor 2024-02-21). The other reading: a company
where the holder intervened directly is barred in any sector. -/
def privateCompanyBarredAnySector (executivePolitical : Bool) (cessation t : Date)
    (f : PrivateCompanyFacts) : Bool :=
  privateCompanyBarred executivePolitical cessation t f ||
  (executivePolitical && withinThreeYears cessation t && !f.returnToPrior && f.directIntervention)

/-- A direct intervention in a company of another sector: the two readings differ. -/
example :
    privateCompanyBarred true ⟨2024, 3, 10⟩ ⟨2025, 3, 10⟩ ⟨false, false, false, true, false⟩ =
      false ∧
    privateCompanyBarredAnySector true ⟨2024, 3, 10⟩ ⟨2025, 3, 10⟩
      ⟨false, false, false, true, false⟩ = true := by decide

/-- Source: Lei 52/2019 [decreto] art. 10 n.º 3 (vigor 2024-02-21). Art. 3 n.º 2 b) representatives: barred in acquiring/concessionaire entities for three years after the disposal/concession they intervened in. -/
def assetRepresentativeBarred (r : Role) (intervened : Bool) (disposal t : Date) : Bool :=
  r == .assetDisposalRepresentative && intervened && withinThreeYears disposal t

/-- Source: Lei 52/2019 [decreto] art. 10 n.º 5 (vigor 2024-02-21). Exceptions to the international-organization bar. -/
inductive IntlException | euInstitution | unSystem | careerReturn | competition | stateNomination
  deriving DecidableEq

/-- Source: Lei 52/2019 [decreto] art. 10 n.º 4 (vigor 2024-02-21). Employment/consultancy in an international organization with which the holder dealt on behalf of Portugal, within three years, unless an n.º 5 exception applies. -/
def intlOrgBarred (executivePolitical dealtWith : Bool) (cessation t : Date)
    (exc : Option IntlException) : Bool :=
  executivePolitical && dealtWith && withinThreeYears cessation t && exc.isNone

/-! ## Art. 11 — sanctions -/

/-- Source: Lei 52/2019 [decreto] art. 11 n.º 1 (vigor 2024-02-21). Provisions whose breach art. 11 sanctions. -/
inductive Infraction
  | art6n2 | art7n2 | art8
  /-- art. 9 n.º `n` -/
  | art9 (n : Nat)
  | art10
  deriving DecidableEq

/-- Source: Lei 52/2019 [decreto] art. 11 n.º 1 (vigor 2024-02-21). Provisions listed in n.º 1 (political offices). -/
def listedPolitical : Infraction → Bool
  | .art6n2 | .art7n2 | .art8 => true
  | .art9 n => (2 ≤ n && n ≤ 6) || n == 11
  | .art10 => false

/-- Source: Lei 52/2019 [decreto] art. 11 n.º 2 (vigor 2024-02-21). Provisions listed in n.º 2 (high public offices). -/
def listedHighOffice : Infraction → Bool
  | .art6n2 | .art8 => true
  | .art7n2 => false
  | .art9 n => (2 ≤ n && n ≤ 5) || n == 11
  | .art10 => false

/-- Source: Lei 52/2019 [decreto] art. 11 n.º 1 (vigor 2024-02-21). The offender. -/
inductive Offender
  | presidentOfRepublic | primeMinister | ombudsman
  | electedPolitical | nonElectedPolitical | highOffice
  /-- art. 3 n.º 2 b) representative (bound by art. 10 n.º 3) -/
  | assetRepresentative
  /-- an entity that hires a former political office holder (n.º 4) -/
  | hiringEntity
  deriving DecidableEq

/-- Source: Lei 52/2019 [decreto] art. 11 n.º 3 (vigor 2024-02-21). Sanctions. -/
inductive Sanction
  | lossOfMandate | dismissal | judicialRemoval | ombudsmanRemovalByAR
  /-- n.º 3: inhibition from political/high offices, in years -/
  | officeInhibition (years : Nat)
  /-- n.º 4: exclusion from financial/tax incentives, in years -/
  | incentiveExclusion (years : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 52/2019 [decreto] art. 11 n.º 3 (vigor 2024-02-21). The inhibition / exclusion lasts three to five years. -/
def periodOk (y : Nat) : Bool := 3 ≤ y && y ≤ 5

/-- Source: Lei 52/2019 [decreto] art. 11 n.º 4 (vigor 2024-02-21). Art. 10 breaches: 3-5 years' office inhibition for the former holder (n.º 3), 3-5 years' incentive exclusion for the hiring entity (n.º 4). -/
def art10Sanction (o : Offender) (years : Nat) : Option Sanction :=
  if periodOk years then
    match o with
    | .hiringEntity => some (.incentiveExclusion years)
    | .highOffice => none
    | _ => some (.officeInhibition years)
  else none

/-- Source: Lei 52/2019 [decreto] art. 11 n.º 5 (vigor 2024-02-21). Breaches of the n.º 1/n.º 2 lists: loss of mandate (elected, except PR), dismissal (non-elected, except PM), judicial removal (high offices), removal of the Ombudsman by the AR. -/
def listSanction (o : Offender) (i : Infraction) : Option Sanction :=
  match o with
  | .ombudsman => if listedPolitical i then some .ombudsmanRemovalByAR else none
  | .electedPolitical => if listedPolitical i then some .lossOfMandate else none
  | .nonElectedPolitical => if listedPolitical i then some .dismissal else none
  | .highOffice => if listedHighOffice i then some .judicialRemoval else none
  | _ => none

/-- Source: Lei 52/2019 [decreto] art. 11 n.º 1 (vigor 2024-02-21). Sanction for an infraction (`none` = no sanction under art. 11). -/
def sanction (o : Offender) (i : Infraction) (years : Nat) : Option Sanction :=
  match i with
  | .art10 => art10Sanction o years
  | _ => listSanction o i

/-- Source: Lei 52/2019 [decreto] art. 2 n.º 1 i) (vigor 1900-01-01). "Os membros dos órgãos executivos do poder local" (used by art. 11 n.º 6 b)). -/
inductive PoliticalKind
  | deputyAR | deputyRegional
  /-- art. 2 n.º 1 i): members of executive bodies of local government -/
  | localExecutive
  | otherPolitical

/-- Source: Lei 52/2019 [decreto] art. 11 n.º 6 (vigor 2024-02-21). Whether the Tribunal
Constitucional applies the sanction to a political office holder. Not the judicial removal (n.º 2,
administrative courts), the Ombudsman's removal (n.º 5, the AR) or the incentive exclusion of the
hiring entities (n.º 4); nor the deputies' loss of mandate, nor anything of local executives. -/
def tcCompetent (k : PoliticalKind) (s : Sanction) : Bool :=
  match k, s with
  | _, .judicialRemoval | _, .ombudsmanRemovalByAR | _, .incentiveExclusion _ => false
  | .deputyAR, .lossOfMandate => false
  | .deputyRegional, .lossOfMandate => false
  | .localExecutive, _ => false
  | _, _ => true

example : [Sanction.judicialRemoval, .ombudsmanRemovalByAR, .incentiveExclusion 3].map
    (tcCompetent .otherPolitical) = [false, false, false] := by decide

/-- Source: Lei 52/2019 [decreto] art. 11 n.º 7 (vigor 2024-02-21). The Ministério Público has standing for the n.º 2 (judicial removal) and n.º 5 (Ombudsman) actions. -/
def mpHasStanding : Sanction → Bool
  | .judicialRemoval | .ombudsmanRemovalByAR => true
  | _ => false

/-- The President and the Prime Minister incur no art. 11 n.º 1 sanction. -/
theorem pr_pm_exempt (i : Infraction) (y : Nat) (h : i ≠ .art10) :
    sanction .presidentOfRepublic i y = none ∧ sanction .primeMinister i y = none := by
  cases i <;> simp_all [sanction, listSanction]

theorem art9_n1_no_art11_sanction (o : Offender) (y : Nat) : sanction o (.art9 1) y = none := by
  cases o <;> simp [sanction, listSanction, listedPolitical, listedHighOffice]

/-- Art. 9 n.º 6 (local-executive extension) is sanctioned only for political holders. -/
theorem art9_n6_political_only :
    ∀ y, sanction .highOffice (.art9 6) y = none ∧ sanction .electedPolitical (.art9 6) y = some .lossOfMandate := by
  intro y; simp [sanction, listSanction, listedPolitical, listedHighOffice]

/-! ## Art. 13 — unified declaration -/

/-- Source: Lei 52/2019 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Filing deadline: 60 days from the start of functions. -/
def initialDeadline (start : Date) : Date := fimDoPrazo start 60

/-- Source: Lei 52/2019 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Filed on time. -/
def initialOnTime (start filed : Date) : Bool := decide (filed ≤ initialDeadline start)

/-- Source: Lei 52/2019 [decreto] art. 13 n.º 2 b) (vigor 1900-01-01). Kinds of financial asset in n.º 2 b). -/
inductive FinAsset | securitiesPortfolio | termDeposit | equivalentInvestment | demandDeposit | creditRight
  deriving DecidableEq

/-- Source: Lei 52/2019 [decreto] art. 13 n.º 2 b) (vigor 1900-01-01). Reading A: the "superior a 50 salários mínimos" threshold applies to the items before it (portfolios, term deposits, equivalents). -/
def mustDeclareA (smn : Cents) (a : FinAsset) (v : Cents) : Bool :=
  match a with
  | .securitiesPortfolio | .termDeposit | .equivalentInvestment => decide (v > 50 * smn)
  | _ => true

/-- Source: Lei 52/2019 [decreto] art. 13 n.º 2 b) (vigor 1900-01-01). Reading B (that of art. 17 n.º 3 e)): the threshold applies to demand deposits and credit rights. -/
def mustDeclareB (smn : Cents) (a : FinAsset) (v : Cents) : Bool :=
  match a with
  | .demandDeposit | .creditRight => decide (v > 50 * smn)
  | _ => true

theorem deposit_threshold_readings_differ (smn : Cents) (h : 0 < smn) :
    mustDeclareA smn .demandDeposit smn = true ∧ mustDeclareB smn .demandDeposit smn = false := by
  simp only [Cents] at *; simp [mustDeclareA, mustDeclareB]; omega

/-- Source: Lei 52/2019 [decreto] art. 13 n.º 4 (vigor 1900-01-01). All fields are mandatory, except the register-of-interests field for equated holders. -/
def interestRegisterMandatory (equated : Bool) : Bool := !equated

/-! ## Art. 14 — updates -/

/-- Source: Lei 52/2019 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Updated declaration within 60 days of cessation, reappointment or re-election. -/
def updateDeadline (event : Date) : Date := fimDoPrazo event 60

/-- Source: Lei 52/2019 [decreto] art. 14 n.º 2 (vigor 1900-01-01). A new declaration is due within 30 days when an asset item changes by more than 50 monthly minimum wages (a) or a new registrable fact occurs (b). -/
def midTermUpdateDue (smn change : Cents) (newRegistrableFact : Bool) : Bool :=
  decide (change.natAbs > 50 * smn) || newRegistrableFact

/-- Source: Lei 52/2019 [decreto] art. 14 n.º 2 (vigor 1900-01-01). 30-day deadline from the triggering fact. -/
def midTermDeadline (fact : Date) : Date := fimDoPrazo fact 30

/-- Source: Lei 52/2019 [decreto] art. 14 n.º 4 (vigor 1900-01-01). Last day for the final
declaration: three years after the end of the office, passed from a Sunday or holiday. -/
def finalDeclarationDate (endOfOffice : Date) : Date := passaFim (addMonths endOfOffice 36)

/-- Source: Lei 52/2019 [decreto] art. 14 n.º 5 (vigor 1900-01-01). The entity's prior notice must be given at least 30 days before the end of the three-year term. -/
def noticeTimely (endOfOffice notice : Date) : Bool :=
  decide (notice.toDays + 30 ≤ (addMonths endOfOffice 36).toDays)

/-- From 29 February 2024 the three years end on Sunday, 28 February 2027: the declaration is in
time on 1 March, and the notice by 29 January. -/
example : finalDeclarationDate ⟨2024, 2, 29⟩ = ⟨2027, 3, 1⟩ ∧
    noticeTimely ⟨2024, 2, 29⟩ ⟨2027, 1, 29⟩ = true ∧
    noticeTimely ⟨2024, 2, 29⟩ ⟨2027, 1, 30⟩ = false := by decide +kernel

/-- Source: Lei 52/2019 [decreto] art. 14 n.º 6 (vigor 1900-01-01). The facts behind an increase must be stated when it exceeds 50 times the minimum wage at the date of the declaration. -/
def mustExplainIncrease (smnAtDeclaration increase : Cents) : Bool := decide (increase > 50 * smnAtDeclaration)

/-! ## Art. 16 — gifts and hospitality -/

/-- Source: Lei 52/2019 [decreto] art. 16 n.º 1 (vigor 1900-01-01). 150 € in cents. -/
def giftThreshold : Cents := 15000

/-- Source: Lei 52/2019 [decreto] art. 16 n.º 1 (vigor 1900-01-01). A gift worth more than 150 € must be presented. -/
def singleGiftPresent (v : Cents) : Bool := decide (v > giftThreshold)

/-- Source: Lei 52/2019 [decreto] art. 16 n.º 1 (vigor 1900-01-01). A gift: its estimated value, and
whether it is of "bens materiais" (else of "serviços"). -/
structure Gift where
  value : Cents
  materialGood : Bool

/-- Source: Lei 52/2019 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Estimated value of the material
goods among `gifts`. -/
def materialTotal (gifts : List Gift) : Cents :=
  (gifts.filter (·.materialGood)).foldl (fun t g => t + g.value) 0

/-- Source: Lei 52/2019 [decreto] art. 16 n.º 2 (vigor 1900-01-01). "Várias ofertas de bens
materiais" from one entity in one year that "perfaçam" 150 € must be communicated. -/
def cumulativeCommunicate (gifts : List Gift) : Bool :=
  decide (2 ≤ (gifts.filter (·.materialGood)).length) &&
  decide (giftThreshold ≤ materialTotal gifts)

/-- Source: Lei 52/2019 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Gift `g`, received after the
gifts `before` (same entity, same year), must be presented under n.º 1, or if it is a material good
and the earlier material goods had already reached 150 €. -/
def giftPresent (before : List Gift) (g : Gift) : Bool :=
  singleGiftPresent g.value || (g.materialGood && decide (giftThreshold ≤ materialTotal before))

/-- Source: Lei 52/2019 [decreto] art. 16 n.º 4 (vigor 1900-01-01). Gifts to a public entity are always registered and delivered; n.º 7: gifts in personal/family relations are not subject to registration; n.º 8: gifts to political parties are outside the law. -/
def giftRegistered (toPublicEntity personal toParty : Bool) (before : List Gift)
    (g : Gift) : Bool :=
  !toParty && (toPublicEntity || (!personal && giftPresent before g))

/-- Source: Lei 52/2019 [decreto] art. 16 n.º 6 (vigor 1900-01-01). Invitations: official ones may be accepted (n.º 5); private ones up to 150 € if compatible with the office (a) or socially adequate (b). -/
def invitationAcceptable (official : Bool) (value : Cents) (compatible sociallyAdequate : Bool) : Bool :=
  official || (decide (value ≤ giftThreshold) && (compatible || sociallyAdequate))

theorem gift_single_vs_cumulative_boundary :
    singleGiftPresent 15000 = false ∧
      cumulativeCommunicate [⟨7500, true⟩, ⟨7500, true⟩] = true := by decide

/-- One gift of 150 € is not "várias ofertas", and a service does not add up with a good. -/
example : cumulativeCommunicate [⟨15000, true⟩] = false ∧
    cumulativeCommunicate [⟨7500, true⟩, ⟨7500, false⟩] = false := by decide

/-- After one material gift of 150 € the next good is presented, and a service of 1 € is not. -/
example : giftPresent [⟨15000, true⟩] ⟨100, true⟩ = true ∧
    giftPresent [⟨15000, true⟩] ⟨100, false⟩ = false ∧
    giftPresent [⟨15000, false⟩] ⟨100, true⟩ = false := by decide

/-- Gift and invitation thresholds meet without gap: a private invitation is acceptable only at values for which a gift would not need presentation. -/
theorem invitation_vs_gift (v : Cents) (c a : Bool) :
    invitationAcceptable false v c a = true → singleGiftPresent v = false := by
  unfold invitationAcceptable singleGiftPresent giftThreshold
  intro h; simp at h ⊢; have := h.1; omega

/-! ## Art. 17 — access and publicity -/

/-- Source: Lei 52/2019 [decreto] art. 17 n.º 2 (vigor 1900-01-01). Elements of the declaration. -/
inductive Element
  /-- n.º 2 a): address, ID and tax numbers, phones, e-mail -/
  | sensitivePersonal
  /-- n.º 2 b): breakdown of services under professional secrecy (register of interests) -/
  | professionalSecrecyServices
  /-- n.º 2 c): data identifying the residence (beyond municipality) or vehicles -/
  | residenceOrVehicleId
  /-- n.º 4: register-of-interests fields -/
  | interestRegister
  /-- n.º 5: income and assets fields (as filtered by n.º 3) -/
  | incomeAndAssets
  /-- n.º 5: art. 13 n.º 2 f) associative memberships -/
  | associativeMembership
  deriving DecidableEq

/-- Source: Lei 52/2019 [decreto] art. 17 n.º 4 (vigor 1900-01-01). Access modes. -/
inductive Access | none | publishedOnline | consultOnRequest
  deriving DecidableEq

/-- Source: Lei 52/2019 [decreto] art. 17 n.º 7 (vigor 1900-01-01). The grounds of an opposition. -/
inductive Opposition
  /-- n.º 7: to the "disponibilização dos elementos não divulgáveis" (n.ºs 2 and 3) -/
  | nonDisclosable
  /-- n.º 8: a "motivo atendível", against access to the "declaração de rendimento e património" -/
  | seriousGround

/-- Source: Lei 52/2019 [decreto] art. 17 n.º 8 (vigor 1900-01-01). Whether an opposition directed
at `e` suspends it (n.º 10). n.º 8 speaks of the "declaração de rendimento e património": the
memberships of art. 13 n.º 2 f), which n.º 5 lists apart, are not counted in it. -/
def suspends (o : Opposition) (e : Element) : Bool :=
  match o with
  | .nonDisclosable => true
  | .seriousGround => e == .incomeAndAssets

/-- Source: Lei 52/2019 [decreto] art. 17 n.º 5 (vigor 1900-01-01). Access to an element; `opposed`
is an opposition directed at it, pending (n.º 10 suspends access) or upheld. -/
def access (e : Element) (opposed : Option Opposition) : Access :=
  if opposed.any (suspends · e) then .none else
  match e with
  | .sensitivePersonal | .professionalSecrecyServices | .residenceOrVehicleId => .none
  | .interestRegister => .publishedOnline
  | .incomeAndAssets | .associativeMembership => .consultOnRequest

/-- Only the register of interests is ever published online (n.º 14). -/
theorem only_interests_published (e : Element) (o : Option Opposition) :
    access e o = .publishedOnline → e = .interestRegister := by
  unfold access
  split
  · simp
  · cases e <;> simp

example : access .interestRegister (some .seriousGround) = .publishedOnline ∧
    access .incomeAndAssets (some .seriousGround) = .none ∧
    access .interestRegister (some .nonDisclosable) = .none := by decide

/-! ## Art. 18 — failure to file -/

/-- Source: Lei 52/2019 [decreto] art. 18 n.º 1 (vigor 1900-01-01). Cure period: 30 consecutive days after the end of the filing deadline (literal reading). -/
def cureDeadline (filingDeadline : Date) : Date := fimDoPrazo filingDeadline 30

/-- Source: Lei 52/2019 [decreto] art. 18 n.º 1 (vigor 1900-01-01). Alternative reading: 30 days from the notification. -/
def cureDeadlineFromNotice (notice : Date) : Date := fimDoPrazo notice 30

theorem cure_readings_differ :
    cureDeadline ⟨2025, 3, 1⟩ ≠ cureDeadlineFromNotice ⟨2025, 3, 15⟩ := by decide +kernel

/-- The end passes from a Sunday or holiday: 60 days from 14 January 2026 (15 March), 30 from 6
February (8 March), 60 from 6 August (5 October) and 30 from 6 March (Easter Sunday). -/
example : initialDeadline ⟨2026, 1, 14⟩ = ⟨2026, 3, 16⟩ ∧
    midTermDeadline ⟨2026, 2, 6⟩ = ⟨2026, 3, 9⟩ ∧
    updateDeadline ⟨2026, 8, 6⟩ = ⟨2026, 10, 6⟩ ∧
    cureDeadline ⟨2026, 3, 6⟩ = ⟨2026, 4, 6⟩ := by decide +kernel

/-- Source: Lei 52/2019 [decreto] art. 18 n.º 2 (vigor 1900-01-01). Missing after notice: a notice
dated before `hoje` («após a notificação»), the last day `limit` passed, and no complete and correct
declaration (`filed`) by it or by the day of the notice. -/
def missingAfterNotice (limit : Date) (notice filed : Option Date) (hoje : Date) : Bool :=
  notice.any (fun n => decide (n < hoje) && !filed.any fun f => decide (f ≤ n)) &&
  emFalta limit hoje filed

/-- Source: Lei 52/2019 [decreto] art. 18 n.º 2 (vigor 1900-01-01). Loss of mandate, dismissal or
judicial removal, except PR, PAR and PM. By the letter the last day is that of `cureDeadline`,
whenever the notice came. -/
def removalAfterNonFiling (isPR isPAR isPM : Bool) (filingDeadline : Date)
    (notice filed : Option Date) (hoje : Date) : Bool :=
  missingAfterNotice (cureDeadline filingDeadline) notice filed hoje && !isPR && !isPAR && !isPM

/-- Source: Lei 52/2019 [decreto] art. 18 n.º 2 (vigor 1900-01-01). The other reading: the last day
is 30 days after the notice (`cureDeadlineFromNotice`). -/
def removalAfterNonFilingFromNotice (isPR isPAR isPM : Bool) (notice filed : Option Date)
    (hoje : Date) : Bool :=
  notice.any (fun n => missingAfterNotice (cureDeadlineFromNotice n) notice filed hoje) &&
  !isPR && !isPAR && !isPM

/-- Filing deadline of 16 March 2026: without a notice nothing is lost; with one, the loss comes
only after 15 April. -/
example : removalAfterNonFiling false false false ⟨2026, 3, 16⟩ none none ⟨2026, 12, 1⟩ = false ∧
    [15, 16].map (fun d => removalAfterNonFiling false false false ⟨2026, 3, 16⟩
      (some ⟨2026, 3, 20⟩) none ⟨2026, 4, d⟩) = [false, true] := by decide +kernel

/-- Notified on 1 June 2026, after the last day: the loss comes on the 2nd, not on that day. -/
example : [1, 2].map (fun d => removalAfterNonFiling false false false ⟨2026, 3, 16⟩
    (some ⟨2026, 6, 1⟩) none ⟨2026, 6, d⟩) = [false, true] := by decide +kernel

/-- Filed late, on 20 April 2026, but before the notice of 1 May: nothing is lost. -/
example : removalAfterNonFiling false false false ⟨2026, 3, 16⟩ (some ⟨2026, 5, 1⟩)
    (some ⟨2026, 4, 20⟩) ⟨2026, 7, 2⟩ = false := by decide +kernel

/-- Notice on 1 June 2026, more than 30 days after a filing deadline of 16 March, and a declaration
filed on 15 June: by the letter the mandate is lost; counted from the notice it is not. -/
theorem late_notice_readings_differ :
    removalAfterNonFiling false false false ⟨2026, 3, 16⟩ (some ⟨2026, 6, 1⟩)
        (some ⟨2026, 6, 15⟩) ⟨2026, 7, 2⟩ = true ∧
      removalAfterNonFilingFromNotice false false false (some ⟨2026, 6, 1⟩)
        (some ⟨2026, 6, 15⟩) ⟨2026, 7, 2⟩ = false := by decide +kernel

/-- Source: Lei 52/2019 [decreto] art. 18 n.º 3 (vigor 1900-01-01). Former holder failing to file after notice: inhibition of 1 to 5 years for offices requiring the declaration, not covering career magistrate functions. -/
def formerHolderInhibitionOk (years : Nat) : Bool := 1 ≤ years && years ≤ 5

/-- Source: Lei 52/2019 [decreto] art. 18 n.º 3 (vigor 1900-01-01). The former holder missing after
notice incurs an inhibition of `years` years. -/
def formerHolderInhibited (filingDeadline : Date) (notice filed : Option Date) (hoje : Date)
    (years : Nat) : Bool :=
  missingAfterNotice (cureDeadline filingDeadline) notice filed hoje &&
  formerHolderInhibitionOk years

example : formerHolderInhibited ⟨2026, 3, 16⟩ none none ⟨2026, 12, 1⟩ 3 = false := by
  decide +kernel

/-- Source: Lei 52/2019 [decreto] art. 18 n.º 3 (vigor 1900-01-01). Whether the inhibition bars a given office. -/
def inhibitionBars (requiresDeclaration careerMagistrate : Bool) : Bool :=
  requiresDeclaration && !careerMagistrate

/-! ## Art. 18-A — crimes and special tax rate -/

/-- Source: Lei 52/2019 [decreto] art. 18-A n.º 1 (vigor 1900-01-01). Penalty frame: prison (months) or fine (days). -/
structure Frame where
  prisonMinMonths : Nat
  prisonMaxMonths : Nat
  fineMaxDays : Nat
  deriving DecidableEq, Repr

/-- Source: Lei 52/2019 [decreto] art. 18-A n.º 2 (vigor 1900-01-01). Conducts. -/
inductive Conduct
  /-- n.º 1: non-filing of the art. 13 declaration after notice (qualified disobedience) -/
  | initialNonFiling
  /-- n.º 2 a): non-filing of the art. 14 n.ºs 3-4 declarations after notice -/
  | finalNonFiling
  /-- n.º 2 b): intentional non-filing of the art. 14 n.º 2 a) update -/
  | intentionalUpdateNonFiling
  /-- n.º 2 c): omission with intent to conceal -/
  | concealment

/-- Source: Lei 52/2019 [decreto] art. 18-A n.º 3 (vigor 1900-01-01). Frame; `taxCompliant` = no
tax-filing default during office or the three-year period, which turns the frame into a fine of up
to 360 days.
Source: DL 48/1995 [corpo] art. 41 n.º 1 (vigor 2007-09-15). "A pena de prisão tem, em regra, a
duração mínima de 1 mês": the minimum of art. 18-A n.º 1, which states none. -/
def frame (c : Conduct) (taxCompliant : Bool) : Frame :=
  if taxCompliant then ⟨0, 0, 360⟩ else
  match c with
  | .initialNonFiling => ⟨1, 36, 0⟩
  | _ => ⟨12, 60, 0⟩

example : (frame .initialNonFiling false).prisonMinMonths = 1 := by decide

theorem final_nonfiling_harsher :
    (frame .initialNonFiling false).prisonMaxMonths < (frame .finalNonFiling false).prisonMaxMonths := by decide

/-- Source: Lei 52/2019 [decreto] art. 18-A n.º 4 (vigor 1900-01-01). 80 % special IRS rate. -/
def specialRate : Rate := 80000

/-- Source: Lei 52/2019 [decreto] art. 18-A n.º 4 (vigor 1900-01-01). Special IRS on unjustified increases above 50 monthly minimum wages (exact, in 10⁻⁵ cent); `none` = the special rate does not apply. -/
def specialTax (smn increase : Cents) : Option Int :=
  if increase > 50 * smn then some (scaled increase specialRate) else none

theorem special_rate_cliff (smn : Cents) :
    specialTax smn (50 * smn) = none ∧ specialTax smn (50 * smn + 1) = some ((50 * smn + 1) * 80000) := by
  simp [specialTax, scaled, specialRate]; omega

/-! ## Art. 25 — transitional rules -/

/-- Source: Lei 52/2019 [decreto] art. 25 n.º 1 (vigor 1900-01-01). Before the electronic platform runs, filing is on paper at the Tribunal Constitucional. -/
def paperFilingAtTC (platformStart filing : Date) : Bool := decide (filing < platformStart)

/-- Source: Lei 52/2019 [decreto] art. 25 n.º 2 (vigor 1900-01-01). The duties apply to holders starting, renewing or ending functions from the law's entry into force. -/
def dutiesApply (entryIntoForce event : Date) : Bool := decide (entryIntoForce ≤ event)

/-- Source: Lei 52/2019 [decreto] art. 25 n.º 3 (vigor 1900-01-01). Re-filing through the platform within 60 days of its start. -/
def platformRefilingDeadline (platformStart : Date) : Date := fimDoPrazo platformStart 60

/-- Source: Lei 52/2019 [decreto] art. 25 n.º 6 (vigor 1900-01-01). Codes of conduct (gift registers) approved within 120 days of entry into force. -/
def codeOfConductDeadline (entryIntoForce : Date) : Date := fimDoPrazo entryIntoForce 120

end Law.Acts.Lei_52_2019.P007
