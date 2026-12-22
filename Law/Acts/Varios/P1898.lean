import Law.Common
import Law.Civil.GeralObrigacoes

/-!
# Varios batch 1898 — DL 22/2013, DL 109/2013, DL 157/2019, DR 30/98, DRR 28/2002/A, Lei 14/2000,
# Lei 9/2002, Lei 14/2008

## Articles formalized (text read from `data/dre.sqlite3`)
* `DL 22/2013 [corpo]` (IFAP delegation of tasks): art. 5 (public entities: protocol ≤ 4 years,
  homologation as condition of effect, exceptional one-year extension at the end of a CAP
  programming period), art. 6 (private/cooperative entities: same, plus prior recognition),
  art. 16 (recognition valid ≤ 4 years, kept until publication of the new EU regulation),
  art. 18 (transition: 90-day decision deadline, 4-year cap on maintained protocols).
* `DL 109/2013 [corpo]` (extinction of the Fundação Alter Real, FAR): art. 4 (usufruct until
  2037-12-31, management powers until 2088-12-31, free reversion), art. 7 (liquidation deadline
  2014-11-20, 15-day report, State bears the remainder of obligations above the transfer valuation),
  art. 8 (90-day deadline to adapt the statutes; prevalence of the decree after it), art. 10
  (who bears the FAR workers' costs from 2013-01-01; cedência exception; agreement by 2013-08-31).
* `DL 157/2019`: [decreto] art. 9 (existing foundations: 3-month transit, 3-month deadline from
  notice, free if timely, double emolument otherwise); [anexo] art. 5 (two-month registration
  deadlines by kind of fact; providência cautelar not compulsory once the main action is registered).
* `DR 30/1998 [decreto]` (Reserva Natural das Berlengas): art. 6 (three-member board, vogal of the
  Câmara de Peniche within 60 days else appointed by the Government, 3-year mandate, monthly
  meetings, president's casting vote), art. 16 (management plan within 3 years of publication).
* `DRR 28/2002/A [corpo]`: art. 2 (composition of the Conselho Consultivo da Administração Pública
  Regional: union representatives ≥ 1/3 of members, capped), art. 5 (semestral ordinary sessions;
  extraordinary on the president's initiative or at the request of a majority of members).
* `Lei 14/2000 [corpo]`: art. 2 (mandatory DCI prescription; when a brand may be named; the closed
  list of technical justifications, incl. treatment > 28 days), art. 4 (re-evaluation at most every
  3 years; delisting conditions), art. 9 (entry into force 60 days after publication; spending
  measures with the 2001 budget).
* `Lei 9/2002 [decreto]`: art. 6 (special pension complement 10,5 % per year of service, 1/12 per
  month), art. 9 (request by 2002-10-31).
* `Lei 14/2008 [corpo]` (sex discrimination in goods and services): art. 10 (contract equalisation,
  publication of judgments within 5 days, consent to publish the victim's identity until the end of
  the hearing), art. 12 (coimas 5–10 / 20–30 × RMMG, doubled for recidivism/retaliation, halved for
  attempt/negligence), art. 13 (accessory sanctions b)–f) ≤ 2 years), art. 16 (60/30/10 split).

## Modelling choices
* Month/year periods use CC art. 279 c) (`Law.Civil.GeralObrigacoes.addMonths`), day periods
  `Date.addDays` with the starting day excluded (CC art. 279 b)).
* Entry-into-force dates from the DB headers and the acts' own entry articles (read this session):
  DL 22/2013 published 2013-02-15, art. 20 "no dia seguinte" → 2013-02-16; DL 109/2013 published
  2013-08-01, art. 12 "no dia seguinte" → 2013-08-02; DL 157/2019 art. 12 → 2020-01-01; DR 30/98
  published 1998-12-23, art. 20 "no dia imediato" → 1998-12-24; Lei 14/2000 published 2000-08-08.
* The RMMG is a parameter (cents). Rates are milli-percent (`Rate`).
* Judgment-laden conditions ("tecnicamente indicado", "eficácia terapêutica duvidosa", requirements of
  arts. 12–13 DL 22/2013, CAP period boundaries) are named `Bool` inputs.
* Lei 14/2008 art. 12: when both aggravation (n.º 3) and mitigation (n.º 4) apply, both factors are
  applied to both limits (the text does not order them; the product is order-independent).

## Theorems
* `ext5_le_one_year`, `ext16_uncapped`, `recognition_lapses_before_protocol`: the protocol
  extension (arts. 5 n.º 6 / 6 n.º 5) is capped at one year and runs to the regulation's *entry into
  force*; the recognition extension (art. 16 n.º 2) has no cap and runs only to its *publication*.
* `liq_state_share_*`: the State bears exactly the excess over the valuation (never negative).
* `coima_gap_nat_leg`, `coima_recid_neg_eq_base`, `coima_neg_leg_vs_nat_recid`: the natural-person
  maximum lies below the legal-person minimum; doubling and halving cancel; overlap cases.
* `split16_total`: the 60/30/10 split is exhaustive.
* `brand_closed_list`, `complement_month_year`: Lei 14/2000 art. 2 b) only through the n.º 3 list;
  12 months of service give the yearly 10,5 %.
* `council_union_floor_infeasible` (depends on the reading, see Findings).

## Findings
* `council_union_floor_infeasible` (depends on the reading): by DRR 28/2002/A art. 2 n.º 1 n) the
  unions have representatives «em número não inferior a um terço dos membros do Conselho e até ao
  limite de seis elementos» (the duplicate al. h) says «cinco»). If each alínea is a different
  person, the others are at least 13: the eight of a)-h) and the five of i)-m), without the
  president, the CCIA representative or any of the «Até três individualidades» of o). One third of
  13 + u then needs u ≥ 7, above both limits. The theorem covers the variants with and without the
  president and the duplicate g), o from 0 to 3, and the limit of 5 or 6; the guests of n.º 2 have
  no vote and are not counted. If one regional director can have the areas of two alíneas (they
  name the members by the areas in which they are «com competência»), the others can be 12; if the
  president is not counted as a member either, six representatives are one third of 18 and the
  defect disappears (with the president, 13 + 6 = 19, and one third needs seven). It also
  disappears if the third is counted on the other members, at most 18, or if the duplicate h) is a
  second union delegation (5 + 6 = 11 seats) and the third applies to the two together, although h)
  and n) each state a third of their own.

## Notes (not findings)
* DRR 28/2002/A art. 2: the DB text has two alíneas g) and h) (CCIA representative; unions "até ao
  limite de cinco") next to the relettered i)–o) — likely leftover lines of the pre-2023 text (DB
  artefact). This is not confirmed: DRR 12/2023/A, which gave the text, is not in the DB.
* DL 22/2013 art. 16 n.º 2 keeps recognition only "até à publicação" of the new EU regulation, while
  arts. 5 n.º 6 / 6 n.º 5 let the protocol run "até à entrada em vigor" (≤ 1 year). A private entity
  may therefore hold an extended protocol after its recognition has lapsed
  (`recognition_lapses_before_protocol`); art. 6 n.º 1 makes recognition a condition of the delegation,
  not expressly of its continuation, so this is recorded as a gap, not a finding.
* DL 109/2013 art. 7 n.º 6 refers to the "transferência de património" under art. 4 n.º 3, which
  transfers management powers over public-domain property (the movable property is in n.º 1); the
  reference is read as written (valuation of that transfer as a parameter).
* DL 109/2013 art. 10 n.º 4 refers to "o acordo referido no n.º 3 do artigo 3.º" (the CL / Parques de
  Sintra agreement); n.º 3 of art. 10 itself mentions no agreement. Read as a reference to art. 3.
* Lei 14/2000 art. 9: the 2001 State Budget law's entry date is not read; it is a parameter.
* Lei 9/2002 art. 9 and DL 109/2013 arts. 7, 10 are spent dated rules; encoded as written.

## Left out
* Lei 14/2000 art. 5 (programmatic duty, 180 days with no stated trigger): triaged.
* Content lists of protocols (arts. 5 n.º 2 / 6 n.º 2 DL 22/2013), monitoring duties, competences.
-/

namespace Law.Acts.Varios.P1898

open Law
open Law.Civil.GeralObrigacoes (addMonths addYears)

/-! ## DL 22/2013 — arts. 5, 6, 16, 18 -/

/-- Source: DL 22/2013 [corpo] art. 5 n.º 1 (vigor 2021-01-01). Maximum protocol term with a public
entity: "pelo período máximo de quatro anos" (months). -/
def maxProtocolMonths : Nat := 48

/-- Source: DL 22/2013 [corpo] art. 6 n.º 1 (vigor 2021-01-01). Same four-year maximum for private
and cooperative entities. -/
def maxProtocolMonthsPriv : Nat := 48

/-- A delegation protocol under DL 22/2013. -/
structure Protocol where
  start : Date
  termMonths : Nat
  homologated : Bool        -- homologation by the agriculture minister
  recognised : Bool         -- recognition (only relevant for private/cooperative entities)

/-- Source: DL 22/2013 [corpo] art. 5 n.º 1 (vigor 2021-01-01). A public-entity protocol is lawful
if its term is at most four years, and produces effects only after homologation. -/
def protocolPublicEffective (p : Protocol) : Bool :=
  p.termMonths ≤ maxProtocolMonths && p.homologated

/-- Source: DL 22/2013 [corpo] art. 6 n.º 1 (vigor 2021-01-01). A private/cooperative protocol also
requires the entity's prior recognition. -/
def protocolPrivateEffective (p : Protocol) : Bool :=
  p.recognised && p.termMonths ≤ maxProtocolMonthsPriv && p.homologated

/-- Context of the CAP programming period at the protocol's end. -/
structure CapContext where
  inLastSemesterOrTransition : Bool  -- term falls in the last semester before the end, or transition
  regPublished : Bool                -- EU regulation for the new period published
  regInForce : Option Date           -- its entry into force, if known

/-- Source: DL 22/2013 [corpo] art. 5 n.º 6 (vigor 2021-01-01). Exceptional extension: only if the
term falls in the last semester before the end of a CAP period or in its transition, and the new EU
regulation has not been published. -/
def extensionAllowed (c : CapContext) : Bool :=
  c.inLastSemesterOrTransition && !c.regPublished

/-- Source: DL 22/2013 [corpo] art. 6 n.º 5 (vigor 2021-01-01). Identical extension rule for
private/cooperative protocols. -/
def extensionAllowedPriv (c : CapContext) : Bool := extensionAllowed c

/-- Source: DL 22/2013 [corpo] art. 5 n.º 6 (vigor 2021-01-01). Latest end of an extended protocol:
until the regulation enters into force, "até ao limite máximo de um ano" after the original term. -/
def extendedEnd (term : Date) (c : CapContext) : Date :=
  if extensionAllowed c then
    match c.regInForce with
    | some r => if r ≤ addYears term 1 then r else addYears term 1
    | none => addYears term 1
  else term

theorem ext5_le_one_year (term : Date) (c : CapContext) :
    extendedEnd term c ≤ addYears term 1 ∨ extendedEnd term c = term := by
  unfold extendedEnd
  split
  · left
    split
    · rename_i r _
      split
      · assumption
      · exact Nat.le_refl _
    · exact Nat.le_refl _
  · right; rfl

/-- Source: DL 22/2013 [corpo] art. 16 n.º 1 (vigor 2021-01-01). Recognition valid at most four
years (months). -/
def maxRecognitionMonths : Nat := 48

/-- Source: DL 22/2013 [corpo] art. 16 n.º 2 (vigor 2021-01-01). End of validity of a recognition
whose four-year term is `term`: if it falls in the last semester / transition, it is kept "até à
publicação da regulamentação europeia" (no cap); `regPub` is that publication date. -/
def recognitionEnd (term : Date) (inLastSemesterOrTransition : Bool) (regPub : Date) : Date :=
  if inLastSemesterOrTransition && term < regPub then regPub else term

/-- Art. 16 n.º 2 has no ceiling: the recognition can outlast the original term by any length. -/
theorem ext16_uncapped (term : Date) (k : Nat) :
    ∃ regPub, recognitionEnd term true regPub = regPub ∧
      (term.key + k < regPub.key) := by
  refine ⟨⟨term.y + k + 1, term.m, term.d⟩, ?_, ?_⟩
  · unfold recognitionEnd
    have : term < (⟨term.y + k + 1, term.m, term.d⟩ : Date) := by
      show term.key < _; unfold Date.key; simp only; omega
    simp [this]
  · unfold Date.key; simp only; omega

/-- A concrete case: protocol and recognition both ending 2027-09-30 in the last semester; the
regulation is published 2028-03-01 and enters into force 2028-06-01. The recognition ends at
publication while the protocol runs to entry into force. -/
theorem recognition_lapses_before_protocol :
    let term : Date := ⟨2027, 9, 30⟩
    let c : CapContext := ⟨true, false, some ⟨2028, 6, 1⟩⟩
    recognitionEnd term true ⟨2028, 3, 1⟩ < extendedEnd term c := by
  decide

/-- Source: DL 22/2013 [corpo] art. 18 n.º 1 (vigor 1900-01-01). Entry into force of DL 22/2013
(art. 20 "no dia seguinte ao da sua publicação", published 2013-02-15) and the 90-day deadline for
the IFAP decision on existing recognitions/protocols. -/
def dl22EntryIntoForce : Date := ⟨2013, 2, 16⟩

/-- Source: DL 22/2013 [corpo] art. 18 n.º 1 (vigor 1900-01-01). "no prazo de 90 dias a contar da
data da entrada em vigor". -/
def art18DecisionDeadline : Date := dl22EntryIntoForce.addDays 90

theorem art18DecisionDeadline_value : art18DecisionDeadline = ⟨2013, 5, 17⟩ := by decide +kernel

/-- Source: DL 22/2013 [corpo] art. 18 n.ºs 1-2 (vigor 1900-01-01). An old recognition/protocol may be
maintained (for at most four years, governed by DL 22/2013) only if arts. 12-13 requirements are met
and the protocol is revised by agreement; `months` is the maintained period. -/
def art18Maintained (reqs12_13 revisedByAgreement : Bool) (months : Nat) : Bool :=
  reqs12_13 && revisedByAgreement && months ≤ 48

/-! ## DL 109/2013 — arts. 4, 7, 8, 10 -/

/-- Source: DL 109/2013 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Usufruct of Companhia das
Lezírias "até 31 de dezembro de 2037". -/
def usufructEnd : Date := ⟨2037, 12, 31⟩

/-- Source: DL 109/2013 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Management and exploitation powers
"até 31 de dezembro de 2088". -/
def managementEnd : Date := ⟨2088, 12, 31⟩

inductive Holder | companhiaLezirias | estado deriving DecidableEq, Repr

/-- Source: DL 109/2013 [corpo] art. 4 n.ºs 2 e 4 (vigor 1900-01-01). Who enjoys the Tapada do
Arneiro / Herdade do Assumar / Casa da Vila on date `t`: CL until the term, then free reversion to
the State. -/
def usufructHolder (t : Date) : Holder :=
  if t ≤ usufructEnd then .companhiaLezirias else .estado

/-- Source: DL 109/2013 [corpo] art. 4 n.ºs 3 e 4 (vigor 1900-01-01). Who holds management powers
over the Mouchões on date `t`. -/
def managementHolder (t : Date) : Holder :=
  if t ≤ managementEnd then .companhiaLezirias else .estado

/-- Source: DL 109/2013 [corpo] art. 4 n.º 4 (vigor 1900-01-01). Compensation due to CL on reversion
"gratuitamente … não podendo … reclamar qualquer indemnização": always zero. -/
def reversionCompensation (_claimed : Cents) : Cents := 0

/-- Source: DL 109/2013 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Liquidation to be concluded "até 20
de novembro de 2014". -/
def liquidationDeadline : Date := ⟨2014, 11, 20⟩

/-- Source: DL 109/2013 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Detailed report and final account
"no prazo de 15 dias, após a data referida no n.º 1". -/
def liquidationReportDeadline : Date := liquidationDeadline.addDays 15

theorem liquidationReportDeadline_value : liquidationReportDeadline = ⟨2014, 12, 5⟩ := by decide +kernel

/-- Source: DL 109/2013 [corpo] art. 7 n.º 6 (vigor 1900-01-01). The State (DGTF) assumes the
remaining FAR obligations "no que exceder a avaliação da transferência de património" to CL. -/
def liquidationStateShare (obligations valuation : Int) : Int :=
  if obligations > valuation then obligations - valuation else 0

theorem liq_state_share_nonneg (o v : Int) : 0 ≤ liquidationStateShare o v := by
  unfold liquidationStateShare; split <;> omega

theorem liq_state_share_zero_iff (o v : Int) : liquidationStateShare o v = 0 ↔ o ≤ v := by
  unfold liquidationStateShare; split <;> omega

/-- Source: DL 109/2013 [corpo] art. 12 (vigor 1900-01-01). "entra em vigor no dia seguinte ao da sua
publicação"; published 2013-08-01. -/
def dl109EntryIntoForce : Date := ⟨2013, 8, 2⟩

/-- Source: DL 109/2013 [corpo] art. 8 n.º 1 (vigor 1900-01-01). CL statutes to be adapted "no prazo
máximo de 90 dias a contar da data da sua entrada em vigor". -/
def statutesDeadline : Date := dl109EntryIntoForce.addDays 90

theorem statutesDeadline_value : statutesDeadline = ⟨2013, 10, 31⟩ := by decide +kernel

/-- Source: DL 109/2013 [corpo] art. 8 n.º 2 (vigor 1900-01-01). The decree prevails over the CL
statutes on date `t` if they were not adapted within the deadline. -/
def decreePrevails (adapted : Option Date) (t : Date) : Bool :=
  decide (statutesDeadline < t) &&
    match adapted with
    | some a => decide (statutesDeadline < a)
    | none => true

/-- Source: DL 109/2013 [corpo] art. 10 n.ºs 1-2 (vigor 1900-01-01). The DGAV and the SG of the
ministry bear the costs of a FAR worker with a public-service contract on date `t` iff `t` is on or
after 2013-01-01, the worker's situation is not yet defined, and the costs are not borne under a
cedência agreement (from the date fixed in it). -/
def dgavBearsCosts (t : Date) (situationDefined : Bool) (cedenciaFrom : Option Date) : Bool :=
  decide ((⟨2013, 1, 1⟩ : Date) ≤ t) && !situationDefined &&
    match cedenciaFrom with
    | some c => decide (t < c)
    | none => true

/-- Source: DL 109/2013 [corpo] art. 10 n.º 4 (vigor 1900-01-01). The agreement of art. 3 n.º 3 "deve
ser celebrado até 31 de agosto de 2013". -/
def agreementDeadline : Date := ⟨2013, 8, 31⟩

def agreementTimely (d : Date) : Bool := decide (d ≤ agreementDeadline)

/-! ## DL 157/2019 — [decreto] art. 9, [anexo] art. 5 -/

/-- Source: DL 157/2019 [decreto] art. 12 (vigor 1900-01-01). Entry into force "no dia 1 de janeiro
de 2020". -/
def dl157EntryIntoForce : Date := ⟨2020, 1, 1⟩

/-- Source: DL 157/2019 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Existing foundations transit to
the register "no prazo de três meses a contar daquela data". -/
def transitDeadline : Date := addMonths dl157EntryIntoForce 3

theorem transitDeadline_value : transitDeadline = ⟨2020, 4, 1⟩ := by decide +kernel

/-- Source: DL 157/2019 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Interested parties must request
the registrations "no prazo de três meses a contar de notificação" (the notice of n.º 3). -/
def foundationRequestDeadline (notice : Date) : Date := addMonths notice 3

/-- Source: DL 157/2019 [decreto] art. 9 n.ºs 5-6 (vigor 1900-01-01). Emolument due for a
registration of n.º 2: free if requested in time, double the emolument if the duty is breached. -/
def foundationRegFee (notice request : Date) (emolument : Cents) : Cents :=
  if request ≤ foundationRequestDeadline notice then 0 else 2 * emolument

theorem foundationRegFee_cliff (notice : Date) (e : Int) (r₁ r₂ : Date)
    (h₁ : r₁ ≤ foundationRequestDeadline notice) (h₂ : ¬ r₂ ≤ foundationRequestDeadline notice) :
    foundationRegFee notice r₂ e - foundationRegFee notice r₁ e = 2 * e := by
  unfold foundationRegFee; simp [h₁, h₂]

inductive RegFact
  | titled (title : Date)                 -- facts of arts. 2-3
  | actionOrProcedure (filed : Date)      -- ações and procedimentos cautelares
  | finalDecision (resJudicata : Date)    -- decisões finais
  deriving Repr

/-- Source: DL 157/2019 [anexo] art. 5 n.ºs 2-4 (vigor 1900-01-01). Two-month deadline, counted from
the title, the filing, or the res judicata, "salvo disposição legal em contrário" (then `special`). -/
def regDeadline (f : RegFact) (special : Option Date := none) : Date :=
  match special with
  | some d => d
  | none =>
    match f with
    | .titled t => addMonths t 2
    | .actionOrProcedure t => addMonths t 2
    | .finalDecision t => addMonths t 2

/-- Source: DL 157/2019 [anexo] art. 5 n.ºs 1 e 5 (vigor 1900-01-01). Registration is compulsory,
except for a providência cautelar when registration of the main action has already been requested. -/
def regCompulsory (isProvidenciaCautelar mainActionRequested : Bool) : Bool :=
  !(isProvidenciaCautelar && mainActionRequested)

/-! ## DR 30/1998 — arts. 6, 16 -/

/-- Source: DR 30/1998 [decreto] art. 20 (vigor 1900-01-01). "entra em vigor no dia imediato ao da
sua publicação"; published 1998-12-23. -/
def dr30EntryIntoForce : Date := ⟨1998, 12, 24⟩

/-- Source: DR 30/1998 [decreto] art. 6 n.º 3 (vigor 1900-01-01). The Câmara de Peniche has "um
prazo de 60 dias após a entrada em vigor" to appoint its vogal. -/
def camaraDeadline : Date := dr30EntryIntoForce.addDays 60

theorem camaraDeadline_value : camaraDeadline = ⟨1999, 2, 22⟩ := by decide +kernel

inductive Appointer | camaraPeniche | governo deriving DecidableEq, Repr

/-- Source: DR 30/1998 [decreto] art. 6 n.ºs 3-4 (vigor 1900-01-01). Who appoints the second vogal:
the Câmara if it appointed in time, otherwise the member of Government for local administration. -/
def vogalAppointer (camaraAppointed : Option Date) : Appointer :=
  match camaraAppointed with
  | some d => if d ≤ camaraDeadline then .camaraPeniche else .governo
  | none => .governo

/-- Source: DR 30/1998 [decreto] art. 6 n.º 5 (vigor 1900-01-01). "O mandato … é de três anos". -/
def mandateEnd (start : Date) : Date := addYears start 3

/-- Source: DR 30/1998 [decreto] art. 6 n.ºs 1 e 7 (vigor 1900-01-01). Decision of the three-member
board: more votes for than against, or a tie decided by the president's casting vote. -/
def boardDecides (forV against : Nat) (presidentFor : Bool) : Bool :=
  forV + against ≤ 3 && (decide (forV > against) || (forV == against && forV > 0 && presidentFor))

/-- Source: DR 30/1998 [decreto] art. 6 n.º 6 (vigor 1900-01-01). Ordinary meetings "uma vez por
mês"; extraordinary when convened by the president, on his own initiative or at a vogal's request. -/
def ordinaryMeetingsPerYear : Nat := 12

/-- Source: DR 30/1998 [decreto] art. 16 (vigor 1900-01-01). Management plan "no prazo máximo de três
anos a contar da data da publicação" (1998-12-23). -/
def planDeadline : Date := addYears ⟨1998, 12, 23⟩ 3

theorem planDeadline_value : planDeadline = ⟨2001, 12, 23⟩ := by decide +kernel

/-! ## DRR 28/2002/A — arts. 2, 5 -/

/-- Source: DRR 28/2002/A [corpo] art. 2 n.º 1 (vigor 2023-04-01). Size of the council with `u` union
representatives and `o` individualidades: the president (if counted), al. a)-h) (8), the duplicate
CCIA line g) (if counted), al. i)-m) (5). -/
def councilSize (withPresident withCCIA : Bool) (u o : Nat) : Nat :=
  (if withPresident then 1 else 0) + 8 + (if withCCIA then 1 else 0) + 5 + u + o

/-- Source: DRR 28/2002/A [corpo] art. 2 n.º 1 h)/n) (vigor 2023-04-01). Union representatives "em
número não inferior a um terço dos membros do Conselho e até ao limite de" `cap` (6 in al. n), 5 in
the duplicate al. h)); individualidades `o` "até três" (al. o)). -/
def unionCompositionOK (withPresident withCCIA : Bool) (cap u o : Nat) : Prop :=
  3 * u ≥ councilSize withPresident withCCIA u o ∧ u ≤ cap ∧ o ≤ 3

/-- Finding (depends on the reading): if each alínea is a different person, the one-third floor and
the cap (5 or 6) cannot both hold. There is no defect if one director can hold two of the alíneas
a)-h) and the president is not counted, or if the third is counted on the other members. -/
theorem council_union_floor_infeasible (wp wc : Bool) (cap u o : Nat) (hcap : cap ≤ 6) :
    ¬ unionCompositionOK wp wc cap u o := by
  unfold unionCompositionOK councilSize
  intro ⟨h1, h2, _⟩
  cases wp <;> cases wc <;> simp at h1 <;> omega

/-- The smallest union delegation meeting the one-third floor (no president, no CCIA, o = 0) is 7. -/
theorem council_min_union : 3 * 7 ≥ councilSize false false 7 0 ∧ ¬ 3 * 6 ≥ councilSize false false 6 0 := by
  decide

/-- Source: DRR 28/2002/A [corpo] art. 5 n.º 2 (vigor 2023-04-01). Ordinary plenary sessions are
"semestrais" (2 a year). -/
def ordinarySessionsPerYear : Nat := 2

/-- Source: DRR 28/2002/A [corpo] art. 5 n.º 2 (vigor 2023-04-01). An extraordinary session is held on
the president's initiative or at the request of a majority of members. -/
def extraordinarySession (presidentInitiative : Bool) (requesters members : Nat) : Bool :=
  presidentInitiative || decide (2 * requesters > members)

/-! ## Lei 14/2000 — arts. 2, 4, 9 -/

/-- Source: Lei 14/2000 [corpo] art. 2 n.º 3 (vigor 2012-03-09). The only admissible technical
justifications: narrow therapeutic margin (per INFARMED), previously reported intolerance, or
continuity of a treatment estimated to last more than 28 days. -/
inductive Justification
  | narrowMargin (perInfarmed : Bool)
  | reportedIntolerance (reportedBefore : Bool)
  | continuity (estimatedDays : Nat)

/-- Source: Lei 14/2000 [corpo] art. 2 n.º 3 (vigor 2012-03-09). Whether a justification is
admissible. -/
def justificationOK : Justification → Bool
  | .narrowMargin p => p
  | .reportedIntolerance r => r
  | .continuity d => decide (d > 28)

/-- Source: Lei 14/2000 [corpo] art. 2 n.ºs 1-2 (vigor 2012-03-09). For SNS reimbursement the DCI is
always mandatory; the brand may additionally be named, when technically indicated, only if (a) there
is no reimbursed generic / only original and licences, or (b) an admissible justification. -/
def brandMayBeNamed (technicallyIndicated noReimbursedGeneric : Bool)
    (j : Option Justification) : Bool :=
  technicallyIndicated &&
    (noReimbursedGeneric || match j with | some j => justificationOK j | none => false)

theorem brand_closed_list (j : Justification) (h : justificationOK j = false) :
    brandMayBeNamed true false (some j) = false := by
  simp [brandMayBeNamed, h]

theorem continuity_28_excluded : justificationOK (.continuity 28) = false := by decide

/-- Source: Lei 14/2000 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Re-evaluation "com uma periodicidade
não superior a três anos" (months). -/
def reevalOK (monthsSinceLast : Nat) : Bool := decide (monthsSinceLast ≤ 36)

/-- Source: Lei 14/2000 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Delisting: doubtful efficacy or
excessive price, provided a reimbursed therapeutic alternative exists. -/
def delist (doubtfulEfficacy tooExpensive alternative : Bool) : Bool :=
  (doubtfulEfficacy || tooExpensive) && alternative

theorem no_delist_without_alternative (a b : Bool) : delist a b false = false := by
  simp [delist]

/-- Source: Lei 14/2000 [corpo] art. 9 (vigor 1900-01-01). Entry into force "60 dias após a sua
publicação" (2000-08-08), except spending measures, which enter with the 2001 State Budget
(`oe2001` parameter). -/
def lei14EntryIntoForce (increasesSpending : Bool) (oe2001 : Date) : Date :=
  if increasesSpending then oe2001 else (⟨2000, 8, 8⟩ : Date).addDays 60

theorem lei14EntryIntoForce_value (d : Date) : lei14EntryIntoForce false d = ⟨2000, 10, 7⟩ := by
  show Date.addDays ⟨2000, 8, 8⟩ 60 = _
  decide +kernel

/-! ## Lei 9/2002 — arts. 6, 9 -/

/-- Source: Lei 9/2002 [decreto] art. 6 n.º 1 (vigor 2026-08-14). Complement rate (milli-percent of
the pension): 10,5 % per year of military service, one twelfth of that per month. -/
def complementRate (years months : Nat) : Int := 10500 * years + 875 * months

theorem complement_month_year (y : Nat) : complementRate y 12 = complementRate (y + 1) 0 := by
  unfold complementRate; omega

/-- Source: Lei 9/2002 [decreto] art. 6 n.ºs 1-2 (vigor 2026-08-14). Complement (in 10⁻⁵ cent) for a
solidarity-regime pensioner, or a PSU holder at or above the normal old-age pension age. -/
def complement (solidarityBeneficiary psuHolder : Bool) (age normalAge : Nat)
    (pension : Cents) (years months : Nat) : Int :=
  if solidarityBeneficiary || (psuHolder && decide (normalAge ≤ age)) then
    scaled pension (complementRate years months)
  else 0

/-- Source: Lei 9/2002 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Request for counting military
service "até 31 de Outubro de 2002". -/
def requestTimely (d : Date) : Bool := decide (d ≤ (⟨2002, 10, 31⟩ : Date))

/-! ## Lei 14/2008 — arts. 10, 12, 13, 16 -/

/-- Source: Lei 14/2008 [corpo] art. 10 n.º 7 (vigor 1900-01-01). Publication of a final civil
judgment "no prazo de cinco dias a contar da notificação judicial". -/
def publicationDeadline (notification : Date) : Date := notification.addDays 5

/-- Source: Lei 14/2008 [corpo] art. 10 n.º 6 (vigor 1900-01-01). The victim's identity is published
only with express consent given by the end of the trial hearing. -/
def identityPublished (consent : Option Date) (hearingEnd : Date) : Bool :=
  match consent with
  | some c => decide (c ≤ hearingEnd)
  | none => false

/-- Source: Lei 14/2008 [corpo] art. 10 n.ºs 3-4 (vigor 1900-01-01). After equalisation, the injured
party's contractual position equals that of the more favoured sex; damages are still available. -/
def equalisedPosition (injured favoured : Int) : Int := max injured favoured

theorem equalised_not_worse (i f : Int) : i ≤ equalisedPosition i f ∧ f ≤ equalisedPosition i f := by
  unfold equalisedPosition; omega

/-- A coima frame (amounts in half-cents in `coimaFrame2`). -/
structure Frame where
  min : Int   -- half-cents
  max : Int
  deriving DecidableEq, Repr

/-- Source: Lei 14/2008 [corpo] art. 12 n.ºs 1-4 (vigor 1900-01-01). Frame for a discriminatory act:
5-10 × RMMG (natural person) or 20-30 × RMMG (legal person); both limits doubled for recidivism or
retaliation (n.º 3); halved for attempt or negligence (n.º 4). Exact in half-cents: amounts are
returned ×2 (i.e. in half-cents) to keep the halving exact. -/
def coimaFrame2 (rmmg : Int) (legalPerson aggravated mitigated : Bool) : Frame :=
  let agg : Int := if aggravated then 2 else 1
  let num : Int := if mitigated then 1 else 2   -- ×2 base, halving gives ×1
  let lo : Int := (if legalPerson then 20 else 5) * agg * num
  let hi : Int := (if legalPerson then 30 else 10) * agg * num
  ⟨lo * rmmg, hi * rmmg⟩

/-- Natural-person maximum is below the legal-person minimum (no aggravation/mitigation). -/
theorem coima_gap_nat_leg (r : Int) (h : 0 < r) :
    (coimaFrame2 r false false false).max < (coimaFrame2 r true false false).min := by
  simp [coimaFrame2]; omega

/-- Doubling and halving together give back the base frame. -/
theorem coima_recid_neg_eq_base (r : Int) (lp : Bool) :
    coimaFrame2 r lp true true = coimaFrame2 r lp false false := by
  cases lp <;> simp [coimaFrame2] <;> omega

/-- A negligent legal person (10-15 RMMG) and a recidivist natural person (10-20 RMMG) share the
minimum; the natural person's maximum is higher. -/
theorem coima_neg_leg_vs_nat_recid (r : Int) (h : 0 < r) :
    (coimaFrame2 r true false true).min = (coimaFrame2 r false true false).min ∧
    (coimaFrame2 r true false true).max < (coimaFrame2 r false true false).max := by
  simp [coimaFrame2]; omega

/-- Source: Lei 14/2008 [corpo] art. 13 n.º 2 (vigor 1900-01-01). Accessory sanctions b)-f) last at
most two years from the final decision; a), g), h) carry no duration limit in the text. -/
def accessoryWithinLimit (alinea : Char) (decision finish : Date) : Bool :=
  if alinea ∈ ['b', 'c', 'd', 'e', 'f'] then decide (finish ≤ addYears decision 2) else true

/-- Source: Lei 14/2008 [corpo] art. 16 (vigor 1900-01-01). Allocation of the coima proceeds:
60 % State, 30 % instructing/applying entity, 10 % CIG (amounts in 10⁻⁵ cent). -/
def split16 (total : Cents) : Int × Int × Int :=
  (scaled total 60000, scaled total 30000, scaled total 10000)

theorem split16_total (t : Int) :
    (split16 t).1 + (split16 t).2.1 + (split16 t).2.2 = scaled t 100000 := by
  simp [split16, scaled]; omega

end Law.Acts.Varios.P1898
