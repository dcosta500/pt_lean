import Law.Common

/-!
# Lei-quadro das fundações (Lei 24/2012): types, transitional rules, transparency, limits, recognition, sanctions

## Articles formalized
Lei 24/2012 [decreto] art. 6 (transitional rules); [anexo] art. 4 (types of foundation, dominant influence), 9
(transparency duties and the funding ban), 10 (ceiling on personnel costs), 11 (sale of initial assets), 13 (Conselho
Consultivo), 13-A (coima for improper use of "fundação"), 21 (who may request recognition, 180-day period), 22
(recognition request, simplified procedure, decision periods), 24 (public-utility status: requirements), 25 (grant,
term and cessation of that status), 35 (causes of extinction), 38 (decision period on amendment/extinction requests),
40, 43, 46 (recognition of solidarity, development-cooperation and higher-education foundations: opinions and their
periods), 53 (organs of regional and local public foundations: fiscal único), 58 (members of organs: bans, 10 % stakes,
10-year limit), 59 (sanctions for art. 58), 61 (30-day communications of public foundations of private law).

## Modelling choices and readings
* Days are plain day numbers (`Nat`, e.g. `Date.toDays`) and periods are nominal (start + n). The act's own counting
  rule is not in the batch and was not read, so no business-day or holiday adjustment is applied.
* The entry into force of the act (needed by art. 6) is not in the DB text read here: it is a parameter `eiv`.
  Month periods use a local `addMonths` (day clamped to the end of the target month).
* Judgment criteria ("influência dominante" inputs aside, "especial significado" a) and b), "atividade relevante",
  "meios adequados", "excecional impacto e relevo sociais", "fim esgotado", "ordem pública") are `Bool` inputs.
* Art. 4 n.º 2: "afetação exclusiva ou maioritária" of the initial financial assets is read as public contributions
  strictly above half of the total; "maioria dos titulares" as strictly more than half of the board.
* Art. 4 n.º 1 b)/c): when all founders are public, b) and c) both fit literally (c) says "em conjunto ou não com
  pessoas de direito privado"). The text gives no criterion; we take the form of creation as an input (`publicLawAct`)
  and prove the overlap (`tipos_b_c_sobrepoem`). Note, not a finding: in practice the form of creation decides.
* Art. 9 n.º 5: "até ao dia 30 de abril" is read as 30 April of the year after the financial year reported on.
  Art. 9 n.º 8 bans funding in the year after the breach in any case, and in any later year while the breach lasts.
* Art. 10 n.º 2: in a tie the "regime mais favorável" is the 75 % ceiling (`empate_servicos`). Art. 10 n.º 5
  compares the average personnel costs with the average annual income over the period of the status (equivalently,
  totals with totals); the text does not say which income is the reference for an average.
* Art. 13: with the regional representative of n.º 2 the council has six members; only then can a vote tie, which is
  why the casting vote is given in that case (`conselho_cinco_sem_empate`, `conselho_seis_empate`).
* Art. 13-A n.º 5: the 50/50 split is kept exact (in half-cents), since the statute does not round.

## Findings
* `ensinoSuperior_parecer_apos_decisao`: depends on the reading. Art. 46 n.º 4 gives the Ministério
  da Educação e Ciência up to 180 days to send its binding opinion on the recognition of a
  higher-education foundation, and n.º 5 makes the missing opinion a ground for refusal. Art. 22
  n.º 9 requires the final decision within 90 days of the request (the simplified procedure is
  excluded by art. 22 n.º 6 a)). Art. 45 n.º 2 (read from the DB, outside the batch) applies the
  previous chapter to these foundations «com as especificidades da presente secção». Art. 46 sets no
  decision period of its own.
  - The 90 days of art. 22 n.º 9 still apply: an opinion sent on time (e.g. on day 150) cannot be
    there at the decision deadline. Arts 40 and 43 do not have the problem
    (`parecer_40_43_dentro_prazo`).
  - The 180 days of art. 46 n.º 4 are one of the "especificidades" and displace the 90 days: the
    decision waits for the opinion. No defect. No theorem encodes this reading.

## Notes (not findings)
* Art. 58 n.º 4 a) bars companies more than 10 % owned by board members (jointly), b) companies in which one member
  with family holds "não inferior a 10 %". At exactly 10 % the answer depends on whether one member or several hold
  it (`dez_por_cento_um_vs_varios`). Both alíneas bar, so there is no conflict; the threshold wording differs.
* Art. 13-A has vigor 2002-01-01 in the DB, before the act itself (2012): a DB artefact.
* Art. 6 refers to fundações "já criadas, em processo de reconhecimento e reconhecidas": the transitional deadlines
  have long expired; formalized anyway because they have a trigger and a sanction.

## Left out
Lists of documents of art. 22 n.º 2/4, 25 n.º 3, 38 n.º 2/3, 43 n.º 3 (no decidable content beyond the dispensation of
22 n.º 7), the competence rules (Primeiro-Ministro with delegation; SGPCM), art. 9 n.º 4/6/7 (content of reports and
other regimes by reference), art. 53 n.º 2 a)-e) (internal competence), art. 58 n.º 7 and art. 61 n.º 4 (references).
-/

namespace Law.Acts.Lei_24_2012.P007

open Law

/-- Calendar months added to a date, day clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 4 — types of foundation -/

inductive FType where
  | privada
  | publicaDireitoPublico
  | publicaDireitoPrivado
  deriving DecidableEq, Repr

structure Founding where
  /-- At least one founder is a person of private law. -/
  privateFounder : Bool
  /-- At least one founder is a public legal person. -/
  publicFounder : Bool
  /-- Initial financial assets contributed by public persons, and total (cents). -/
  publicAssets : Nat
  totalAssets : Nat
  /-- Board seats the public persons may appoint or dismiss, and board size. -/
  publicSeats : Nat
  boardSize : Nat
  /-- All-public foundation created by an act of public law (the text has no criterion; see header). -/
  publicLawAct : Bool

/-- Source: Lei 24/2012 [anexo] art. 4 n.º 2 (vigor 2022-01-01). Dominant influence: exclusive or majority
allocation of the initial financial assets (a), or the right to appoint or dismiss most of the board (b). -/
def dominant (f : Founding) : Bool :=
  f.publicFounder && (decide (2 * f.publicAssets > f.totalAssets) || decide (2 * f.publicSeats > f.boardSize))

/-- Source: Lei 24/2012 [anexo] art. 4 n.º 1 (vigor 2022-01-01). Literal fit of each type. -/
def fitsPrivada (f : Founding) : Bool := f.privateFounder && !dominant f
def fitsPublicaDP (f : Founding) : Bool := f.publicFounder && !f.privateFounder
def fitsPublicaDPriv (f : Founding) : Bool := f.publicFounder && dominant f

/-- Source: Lei 24/2012 [anexo] art. 4 n.º 1 (vigor 2022-01-01). Classification; all-public founders split by the
form of creation (input). -/
def classify (f : Founding) : FType :=
  if f.publicFounder && !f.privateFounder then
    (if f.publicLawAct then .publicaDireitoPublico else .publicaDireitoPrivado)
  else if dominant f then .publicaDireitoPrivado else .privada

/-- For mixed founders a) and c) are exclusive and exhaustive (dominance decides). -/
theorem tipos_a_c_particao (f : Founding) (h : f.privateFounder = true) :
    (fitsPrivada f = true ∨ fitsPublicaDPriv f = true) ∧ ¬(fitsPrivada f = true ∧ fitsPublicaDPriv f = true) := by
  simp only [fitsPrivada, fitsPublicaDPriv, h, dominant]
  cases f.publicFounder <;> cases decide (2 * f.publicAssets > f.totalAssets) <;>
    cases decide (2 * f.publicSeats > f.boardSize) <;> simp

/-- An all-public foundation with any initial assets fits both b) and c). -/
theorem tipos_b_c_sobrepoem (f : Founding) (hp : f.publicFounder = true) (hq : f.privateFounder = false)
    (ha : f.publicAssets = f.totalAssets) (hpos : 0 < f.totalAssets) :
    fitsPublicaDP f = true ∧ fitsPublicaDPriv f = true := by
  have : 2 * f.publicAssets > f.totalAssets := by omega
  simp [fitsPublicaDP, fitsPublicaDPriv, dominant, hp, hq, this]

/-! ## Art. 6 — transitional rules (decreto) -/

/-- Whose rule governs a point where the new regime and the founder's will differ. -/
inductive Governs where
  | newRegime
  | founderWill
  deriving DecidableEq, Repr

/-- Source: Lei 24/2012 [decreto] art. 6 n.º 1, 2 e 8 (vigor 1900-01-01). Existing foundations: the new regime
applies (not at all to the reinforced-autonomy public universities and the A3ES, n.º 8); for private foundations the
founder's will prevails where contrary (n.º 1); public ones have no such exception (n.º 2). -/
def governs (kind : FType) (excludedN8 contraryToFounder : Bool) : Option Governs :=
  if excludedN8 then none
  else if kind = .privada && contraryToFounder then some .founderWill
  else some .newRegime

theorem publica_sem_vontade_fundador (k : FType) (hk : k ≠ .privada) (c : Bool) :
    governs k false c = some .newRegime := by
  cases k <;> simp_all [governs]

/-- Source: Lei 24/2012 [decreto] art. 6 n.º 3 (vigor 1900-01-01). Last day for the recognition services to notify
applicants with pending requests: 60 days after entry into force. -/
def notifyDeadline (eiv : Nat) : Nat := eiv + 60

/-- Source: Lei 24/2012 [decreto] art. 6 n.º 4, 5, 6 e 7 (vigor 1900-01-01). Six-month adaptation period. -/
def adaptDeadline (eiv : Date) : Date := addMonths eiv 6

structure Existing where
  kind : FType
  /-- Holds public-utility status (n.º 4) and whether administratively attributed (n.º 7). -/
  hasUP : Bool
  upAdministrative : Bool
  /-- Created by decree-law: adaptation by decree-law instead (n.º 5). -/
  createdByDL : Bool
  /-- Date it adapted name, statutes and organs (n.º 4), date it requested confirmation of the status (n.º 7). -/
  adaptedOn : Option Date
  confirmationRequestedOn : Option Date

def onTime (o : Option Date) (dl : Date) : Bool :=
  match o with
  | some d => decide (d ≤ dl)
  | none => false

/-- Source: Lei 24/2012 [decreto] art. 6 n.º 4 e 7 (vigor 1900-01-01). The public-utility status lapses after the
six months if a private foundation did not adapt (n.º 4, DL-created ones excepted by n.º 5), or if a private or public
private-law foundation with administratively attributed status did not request confirmation (n.º 7). -/
def upLapses (e : Existing) (eiv today : Date) : Bool :=
  let dl := adaptDeadline eiv
  decide (dl < today) && e.hasUP &&
    ((e.kind = .privada && !e.createdByDL && !onTime e.adaptedOn dl) ||
     ((e.kind = .privada || e.kind = .publicaDireitoPrivado) && e.upAdministrative &&
       !onTime e.confirmationRequestedOn dl))

/-- Source: Lei 24/2012 [decreto] art. 6 n.º 5 e 6 (vigor 1900-01-01). After the period, the law prevails over the
unrevised statutes of the foundations of n.º 4; DL-created ones keep their statutes until the adapting decree-law. -/
def lawPrevailsOverStatutes (e : Existing) (eiv today : Date) (adaptingDLInForce : Bool) : Bool :=
  if e.createdByDL then adaptingDLInForce
  else decide (adaptDeadline eiv < today) && ((e.kind = .privada && e.hasUP) || e.kind != .privada) &&
    !onTime e.adaptedOn (adaptDeadline eiv)

/-- Public foundations are bound to adapt but no lapse attaches to a public-law foundation's failure. -/
theorem publicaDP_nunca_caduca (e : Existing) (h : e.kind = .publicaDireitoPublico) (eiv t : Date) :
    upLapses e eiv t = false := by
  simp [upLapses, h]

/-- Source: Lei 24/2012 [decreto] art. 6 n.º 9 (vigor 1900-01-01). The FCT, I. P. is exempt from art. 8 n.º 1 of the
framework law. -/
def art8n1Applies (isFCT : Bool) : Bool := !isFCT

/-! ## Art. 9 — transparency -/

/-- Source: Lei 24/2012 [anexo] art. 9 n.º 1 a) e b) (vigor 2022-01-01). 30 days to communicate the composition of
organs (from designation/change) and to send the annual reports (from their approval). -/
def communicationDeadline (event : Nat) : Nat := event + 30

/-- Source: Lei 24/2012 [anexo] art. 9 n.º 5 (vigor 2022-01-01). Annual report approved by 30 April (of the year after
the financial year, reading) and public within 30 days of approval. -/
def approvalOnTime (fy : Nat) (approval : Date) : Bool := decide (approval ≤ ⟨fy + 1, 4, 30⟩)
def publicationDeadline (approval : Date) : Date := approval.addDays 30

/-- Source: Lei 24/2012 [anexo] art. 9 n.º 2 e 3 (vigor 2022-01-01). Extra website information for private
foundations with public-utility status and public ones (n.º 2); legal certification of accounts (n.º 1 c)) only if
the DL 36-A/2011 art. 12 n.º 1-2 criteria are met (n.º 3, criteria an input). -/
def extraInfoRequired (kind : FType) (hasUP : Bool) : Bool := kind != .privada || hasUP
def certificationRequired (meetsCriteria : Bool) : Bool := meetsCriteria

/-- Source: Lei 24/2012 [anexo] art. 9 n.º 8 (vigor 2022-01-01). Funding ban: in the economic year after the breach,
and in any year while it lasts (`curedIn` = year the breach ended, if any). -/
def fundingBanned (breachYear : Nat) (curedIn : Option Nat) (year : Nat) : Bool :=
  year == breachYear + 1 ||
    (decide (breachYear ≤ year) && match curedIn with
      | none => true
      | some c => decide (year < c))

/-- Curing the breach in the same year does not avoid the ban in the next year. -/
theorem cura_mesmo_ano_nao_evita (y : Nat) : fundingBanned y (some y) (y + 1) = true := by
  simp [fundingBanned]

/-! ## Art. 10 — ceiling on personnel costs -/

inductive Activity where
  | grants
  | services
  deriving DecidableEq, Repr

/-- Source: Lei 24/2012 [anexo] art. 10 n.º 1 a) e b) (vigor 2022-01-01). 15 % of annual income for grant-giving
foundations, 75 % for service-providing ones (milli-percent). -/
def ceiling : Activity → Rate
  | .grants => 15000
  | .services => 75000

/-- Source: Lei 24/2012 [anexo] art. 10 n.º 2 (vigor 2022-01-01). The larger component in the accounts decides; in a
tie, the more favourable regime (the higher ceiling). -/
def activityOf (grantsAmt servicesAmt : Nat) : Activity :=
  if grantsAmt > servicesAmt then .grants
  else if servicesAmt > grantsAmt then .services
  else if ceiling .services ≥ ceiling .grants then .services else .grants

theorem empate_servicos (x : Nat) : activityOf x x = .services := by simp [activityOf, ceiling]

/-- Source: Lei 24/2012 [anexo] art. 10 n.º 1 (vigor 2022-01-01). Only private foundations with public-utility status
and public foundations are bound; costs within the ceiling. -/
def withinCeiling (kind : FType) (hasUP : Bool) (personnel income : Nat) (a : Activity) : Bool :=
  !(kind != .privada || hasUP) || decide ((personnel : Int) * 100000 ≤ (income : Int) * ceiling a)

/-- Source: Lei 24/2012 [anexo] art. 10 n.º 5 e 6 (vigor 2022-01-01). Breach over the status period (totals, i.e.
averages) is a ground for revocation/refusal of renewal, unless the competent entity, on a reasoned request and a
favourable Conselho Consultivo opinion, decides otherwise given exceptional social impact. -/
def revoked (kind : FType) (hasUP : Bool) (totPersonnel totIncome totGrants totServices : Nat)
    (requested exceptionalImpact favourableOpinion entityWaives : Bool) : Bool :=
  !withinCeiling kind hasUP totPersonnel totIncome (activityOf totGrants totServices) &&
    !(requested && exceptionalImpact && favourableOpinion && entityWaives)

/-- Cliff: personnel at 50 % of income is compliant if services outweigh grants by 1 cent, a breach the other way. -/
theorem limite_salto (g : Nat) (inc : Nat) (hinc : 0 < inc) :
    withinCeiling .privada true inc (2 * inc) (activityOf g (g + 1)) = true ∧
    withinCeiling .privada true inc (2 * inc) (activityOf (g + 1) g) = false := by
  have h1 : activityOf g (g + 1) = .services := by
    unfold activityOf; rw [if_neg (by omega), if_pos (by omega)]
  have h2 : activityOf (g + 1) g = .grants := by
    unfold activityOf; rw [if_pos (by omega)]
  rw [h1, h2]
  simp only [withinCeiling, ceiling]
  constructor <;> simp <;> omega

/-! ## Art. 11 — sale of initial assets -/

/-- Source: Lei 24/2012 [anexo] art. 11 n.º 2 (vigor 2022-01-01). Special significance: essential to the object,
declared so by the founder, or worth more than 20 % of the patrimony in the last approved balance sheet. -/
def specialSignificance (essential declared : Bool) (value patrimony : Nat) : Bool :=
  essential || declared || decide (100 * value > 20 * patrimony)

/-- Source: Lei 24/2012 [anexo] art. 11 n.º 1 (vigor 2022-01-01). Authorization (on pain of nullity) for private
foundations with public-utility status and public ones, for assets given by the founder(s), specified in the act of
institution, with special significance. -/
def needsAuthorization (kind : FType) (hasUP specifiedInAct special : Bool) : Bool :=
  (kind != .privada || hasUP) && specifiedInAct && special

def saleNull (needsAuth authorized : Bool) : Bool := needsAuth && !authorized

/-- Source: Lei 24/2012 [anexo] art. 11 n.º 3 (vigor 2022-01-01). For a private foundation with public-utility status
refusal is lawful only if the sale jeopardises the purposes in a hardly reversible way or the economic viability. -/
def refusalLawful (kind : FType) (jeopardises : Bool) : Bool := kind != .privada || jeopardises

/-- Source: Lei 24/2012 [anexo] art. 11 n.º 4 e 5 (vigor 2022-01-01). Decision within 45 days of the request
(instruction within 30); without a final decision by then, tacit approval. -/
def authDecisionDeadline (entry : Nat) : Nat := entry + 45
def authInstructionDeadline (entry : Nat) : Nat := entry + 30

def authStatus (entry today : Nat) (decision : Option (Nat × Bool)) : Option Bool :=
  match decision with
  | some (d, ok) => if d ≤ authDecisionDeadline entry ∧ d ≤ today then some ok
      else if today > authDecisionDeadline entry then some true else none
  | none => if today > authDecisionDeadline entry then some true else none

/-- A late refusal does not undo the tacit approval. -/
theorem recusa_tardia_ineficaz (e t d : Nat) (hd : d > e + 45) (ht : t > e + 45) :
    authStatus e t (some (d, false)) = some true := by
  simp only [authStatus, authDecisionDeadline]
  rw [if_neg (by omega), if_pos (by omega)]

/-- Exactly 20 % is not "superior a 20 %". -/
theorem vinte_por_cento_exato (p : Nat) : specialSignificance false false (p) (5 * p) = false := by
  simp [specialSignificance]; omega

/-! ## Art. 13 — Conselho Consultivo -/

/-- Source: Lei 24/2012 [anexo] art. 13 n.º 1 e 2 (vigor 2022-01-01). Five members (three personalities, one of
whom presides, plus Finance and Solidarity representatives), plus a regional representative when foundations seated in
an autonomous region are on the agenda; the president then has the casting vote. -/
def members (regional : Bool) : Nat := 3 + 2 + (if regional then 1 else 0)

def passes (regional : Bool) (yes : Nat) (presidentYes : Bool) : Bool :=
  if 2 * yes > members regional then true
  else if regional && 2 * yes == members regional then presidentYes else false

theorem conselho_cinco_sem_empate (yes : Nat) : 2 * yes ≠ members false := by simp [members]; omega
theorem conselho_seis_empate : 2 * 3 = members true := by decide

/-- Source: Lei 24/2012 [anexo] art. 13 n.º 4 (vigor 2022-01-01). Five-year non-renewable mandate, which ends only when
the new members take office (so it may run longer than five years). -/
def mandateEnd (start : Date) (newMembersTakeOffice : Date) : Date :=
  if newMembersTakeOffice < ⟨start.y + 5, start.m, start.d⟩ then ⟨start.y + 5, start.m, start.d⟩
  else newMembersTakeOffice
def mayBeReappointed (servedBefore : Bool) : Bool := !servedBefore

/-! ## Art. 13-A — coima -/

/-- Source: Lei 24/2012 [anexo] art. 13-A n.º 1 (vigor 2002-01-01). Coima frame in cents: 50–1000 € for natural
persons, 500–10 000 € for legal persons. -/
def coimaFrame (legalPerson : Bool) : Nat × Nat := if legalPerson then (50000, 1000000) else (5000, 100000)

/-- Source: Lei 24/2012 [anexo] art. 13-A n.º 2 e 3 (vigor 2002-01-01). Not punishable while the 180-day period of art.
21 n.º 2 runs, nor while a request filed within it awaits decision; attempt is punishable. -/
def punishable (improperUse attempt : Bool) (institution today : Nat) (requested : Option Nat) (decided : Bool) :
    Bool :=
  (improperUse || attempt) &&
    !(decide (today ≤ institution + 180) ||
      (match requested with
       | some r => decide (r ≤ institution + 180) && !decided
       | none => false))

/-- A request filed one day late gives no protection even while it is pending. -/
theorem pedido_tardio_sem_protecao (i : Nat) :
    punishable true false i (i + 200) (some (i + 181)) false = true := by
  simp [punishable]

/-- Source: Lei 24/2012 [anexo] art. 13-A n.º 5 e 6 (vigor 2002-01-01). Proceeds (in half-cents): 50 % State,
50 % SGPCM; all to the region when applied there. Returns (State, SGPCM, region). -/
def proceeds (coima : Nat) (regional : Bool) : Nat × Nat × Nat :=
  if regional then (0, 0, 2 * coima) else (coima, coima, 0)

theorem proceeds_total (c : Nat) (r : Bool) :
    (proceeds c r).1 + (proceeds c r).2.1 + (proceeds c r).2.2 = 2 * c := by
  cases r <;> simp [proceeds] <;> omega

/-! ## Art. 21 — who may request recognition -/

inductive Requester where
  | founderOrHeir
  | founderAgent
  | testamentaryExecutor
  | notaryOfInstitution
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 24/2012 [anexo] art. 21 n.º 1 e 2 (vigor 1900-01-01). Legitimacy to request recognition of a private
foundation, within 180 days of its institution (or ex officio by the competent entity). -/
def requestAdmissible (r : Requester) (institution filed : Nat) : Bool :=
  r != .other && decide (filed ≤ institution + 180)

/-! ## Art. 22 — recognition request -/

/-- Source: Lei 24/2012 [anexo] art. 22 n.º 6 (vigor 2022-01-01). Cumulative conditions of the simplified procedure. -/
def simplifiedAvailable (onlyPrivateFounders ipssPurpose cooperationPurpose higherEdPurpose cashOnly modelStatutes :
    Bool) : Bool :=
  onlyPrivateFounders && !ipssPurpose && !cooperationPurpose && !higherEdPurpose && cashOnly && modelStatutes

/-- Source: Lei 24/2012 [anexo] art. 22 n.º 9 (vigor 2022-01-01). Final decision within 90 days (normal) or 30 days
(simplified) of the request. -/
def recognitionDecisionDeadline (entry : Nat) (simplified : Bool) : Nat := entry + if simplified then 30 else 90

/-- Source: Lei 24/2012 [anexo] art. 22 n.º 3 e 7 (vigor 2022-01-01). Sufficient endowment presumed at or above the
portaria value (parameter), except for higher-education foundations, which may be asked for more; the simplified
procedure dispenses elements g) and i) of n.º 2. -/
def endowmentPresumed (higherEd : Bool) (patrimony portariaValue : Nat) : Bool :=
  !higherEd && decide (patrimony ≥ portariaValue)
def elementRequired (simplified : Bool) (alinea : Char) : Bool := !(simplified && (alinea == 'g' || alinea == 'i'))

/-! ## Art. 24 and 25 — public-utility status -/

/-- Source: Lei 24/2012 [anexo] art. 24 n.º 1 e 2 (vigor 1900-01-01). Cumulative requirements, and when a private
foundation may apply: after three years of effective relevant operation, or right after recognition if the majority
founder(s) already have the status. -/
def upRequirements (relevantActivity regularStatutes noMainCompetition adequateMeans : Bool) : Bool :=
  relevantActivity && regularStatutes && noMainCompetition && adequateMeans
def mayApplyForUP (yearsOperating : Nat) (majorityFounderHasUP recognized : Bool) : Bool :=
  recognized && (decide (yearsOperating ≥ 3) || majorityFounderHasUP)

/-- Source: Lei 24/2012 [anexo] art. 25 n.º 4 e 5 (vigor 1900-01-01). The request is refused if any requirement of
art. 24 is missing; administrative status lasts five years, renewable for equal successive periods on request. -/
def grantUP (meetsReqs : Bool) : Bool := meetsReqs
def upExpiryYear (grantYear renewals : Nat) : Nat := grantYear + 5 * (renewals + 1)

/-- Source: Lei 24/2012 [anexo] art. 25 n.º 6 (vigor 1900-01-01). Causes of cessation: extinction, lapse, decision on
loss of a requirement, serious or repeated breach of duties. -/
def upCeases (extinct lapsed lostRequirement seriousBreach : Bool) : Bool :=
  extinct || lapsed || lostRequirement || seriousBreach

/-! ## Art. 35 — extinction -/

/-- Source: Lei 24/2012 [anexo] art. 35 n.º 1 (vigor 2022-01-01). Extinction by operation of law: term expired,
other cause in the act of institution, closure of insolvency without admissible continuation. -/
def extinctByLaw (temporary : Bool) (termEnd today : Nat) (otherCause insolvencyClosed continuationAdmissible : Bool) :
    Bool :=
  (temporary && decide (termEnd ≤ today)) || otherCause || (insolvencyClosed && !continuationAdmissible)

/-- Source: Lei 24/2012 [anexo] art. 35 n.º 2 (vigor 2022-01-01). Administrative extinction (after hearing the
Conselho Consultivo): purpose exhausted/impossible, real purpose differs, or no relevant activity in the preceding
three years. -/
def mayBeExtinguishedAdmin (exhausted realPurposeDiffers : Bool) (yearsWithoutRelevantActivity : Nat)
    (councilHeard : Bool) : Bool :=
  councilHeard && (exhausted || realPurposeDiffers || decide (yearsWithoutRelevantActivity ≥ 3))

/-- Source: Lei 24/2012 [anexo] art. 35 n.º 3 (vigor 2022-01-01). Judicial extinction on action of the Ministério
Público or the recognition entity: illicit/immoral means systematically, or contrary to public order. -/
def mayBeExtinguishedJudicially (byMPorEntity illicitMeans contraryPublicOrder : Bool) : Bool :=
  byMPorEntity && (illicitMeans || contraryPublicOrder)

/-! ## Art. 38 — decision period -/

/-- Source: Lei 24/2012 [anexo] art. 38 n.º 4 (vigor 1900-01-01). Decisions on amendment of statutes, transformation
and extinction of private foundations within 60 days of the request. -/
def changeDecisionDeadline (entry : Nat) : Nat := entry + 60

/-! ## Arts 40, 43, 46 — recognition of special foundations -/

/-- Source: Lei 24/2012 [anexo] art. 40 n.º 4, 5 e 6 (vigor 2015-10-10). Solidarity foundations: MSESS opinion within
45 days for an IPSS (n.º 4); the Health/Education binding opinion reaches MSESS within 15 days (n.º 5); MSESS sends
the file with its definitive opinion within 45 days, or 60 for health or education foundations (n.º 6). -/
def opinion40Deadline (entry : Nat) (healthOrEducation : Bool) : Nat := entry + if healthOrEducation then 60 else 45
def sectoralOpinion40Deadline (asked : Nat) : Nat := asked + 15

/-- Source: Lei 24/2012 [anexo] art. 43 n.º 4 (vigor 2015-10-10). Development-cooperation foundations: MNE opinion
within 45 days. -/
def opinion43Deadline (entry : Nat) : Nat := entry + 45

/-- Source: Lei 24/2012 [anexo] art. 46 n.º 4 (vigor 2015-10-10). Higher-education foundations: MEC opinion within
180 days. -/
def opinion46Deadline (entry : Nat) : Nat := entry + 180

/-- Source: Lei 24/2012 [anexo] art. 40 n.º 7, art. 43 n.º 5, art. 46 n.º 5 (vigor 2015-10-10). The opinions are
mandatory and binding; their absence is a ground for refusal. -/
def refusalGround (opinionAt : Option Nat) (decisionDay : Nat) (favourable : Bool) : Bool :=
  match opinionAt with
  | some d => decide (d > decisionDay) || !favourable
  | none => true

/-- The special foundations never use the simplified procedure (art. 22 n.º 6 a)). -/
theorem especiais_sem_simplificado (o c h a b : Bool) (hs : c = true ∨ h = true ∨ a = true) :
    simplifiedAvailable o a c h b true = false := by
  cases o <;> cases a <;> cases c <;> cases h <;> cases b <;> simp_all [simplifiedAvailable]

/-- The opinion periods of arts 40 and 43 end within the 90-day decision period of art. 22 n.º 9. -/
theorem parecer_40_43_dentro_prazo (e : Nat) (ho : Bool) :
    opinion40Deadline e ho ≤ recognitionDecisionDeadline e false ∧
    opinion43Deadline e ≤ recognitionDecisionDeadline e false := by
  cases ho <;> simp [opinion40Deadline, opinion43Deadline, recognitionDecisionDeadline]

/-- Finding that depends on the reading: a MEC opinion sent on day 150 is on time under art. 46
n.º 4. If the 90 days of art. 22 n.º 9 still apply, it is missing at the decision deadline, which
art. 46 n.º 5 makes a ground for refusal. If the 180 days displace them (art. 45 n.º 2), there is no
defect. -/
theorem ensinoSuperior_parecer_apos_decisao (e : Nat) :
    e + 150 ≤ opinion46Deadline e ∧
    refusalGround (some (e + 150)) (recognitionDecisionDeadline e false) true = true := by
  simp [opinion46Deadline, refusalGround, recognitionDecisionDeadline]

/-! ## Art. 53 — regional and local public foundations -/

/-- Source: Lei 24/2012 [anexo] art. 53 n.º 2 f) e g) (vigor 2015-10-10). Fiscal único: a ROC or ROC company; five-
year mandate renewable once. -/
def fiscalEligible (isROC : Bool) : Bool := isROC
def fiscalMayBeRenewed (mandatesServed : Nat) : Bool := decide (mandatesServed < 2)
def fiscalMaxYears : Nat := 5 * 2

/-! ## Art. 58 and 59 — members of organs -/

/-- Source: Lei 24/2012 [anexo] art. 58 n.º 1 (vigor 2015-10-10). Holders of organs of a public legal person
appointed cumulatively to boards of foundations it created or sponsors receive no pay for that post. -/
def accumulatedPayAllowed (holderOfSponsor : Bool) : Bool := !holderOfSponsor

/-- Source: Lei 24/2012 [anexo] art. 58 n.º 4 (vigor 2015-10-10). Companies barred from benefits of a public foundation
of private law (stakes in milli-percent): a) board members/relatives jointly above 10 %; b) one member with relatives
at least 10 %; c) the foundation above 10 %. -/
def companyBarred (membersJoint oneMemberWithFamily foundationStake : Rate) : Bool :=
  decide (membersJoint > 10000) || decide (oneMemberWithFamily ≥ 10000) || decide (foundationStake > 10000)

/-- 10 % held by one member is barred; 10 % split 5 + 5 between two unrelated members is not. -/
theorem dez_por_cento_um_vs_varios :
    companyBarred 10000 10000 0 = true ∧ companyBarred 10000 5000 0 = false := by decide

/-- Source: Lei 24/2012 [anexo] art. 58 n.º 2, 3, 5 e 6 (vigor 2015-10-10). A board member (and, adapted, direction
and supervisory members) breaches the rules by other activities in or contracts after office with the foundation or
entities it supports, by voting despite an interest, or by serving more than 10 years. -/
def maxYearsInOffice : Nat := 10
def overTerm (yearsServed : Nat) : Bool := decide (yearsServed > maxYearsInOffice)
def incompatible (otherActivity postMandateContract votedWithInterest : Bool) : Bool :=
  otherActivity || postMandateContract || votedWithInterest

structure Sanctions where
  mandateLapses : Bool
  actsNull : Bool
  dismissed : Bool
  /-- Years of disqualification from organs of public foundations of private law. -/
  disqualificationYears : Nat
  mustRefund : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 24/2012 [anexo] art. 59 n.º 1, 2 e 3 (vigor 1900-01-01). Over-term: the current mandate lapses;
breach of art. 58 n.º 2-4: nullity, dismissal, five-year disqualification and refund with default interest, without
compensation. -/
def sanctions (yearsServed : Nat) (breach58_2to4 : Bool) : Sanctions :=
  { mandateLapses := overTerm yearsServed
    actsNull := breach58_2to4
    dismissed := breach58_2to4
    disqualificationYears := if breach58_2to4 then 5 else 0
    mustRefund := breach58_2to4 }

/-! ## Art. 61 — publicity -/

/-- Source: Lei 24/2012 [anexo] art. 61 n.º 1 e 2 (vigor 2015-10-10). 30 days to communicate to the Presidência do
Conselho de Ministros changes of statutes or purposes, merger or extinction, changes of funders, changes in the organs,
and the annual report and accounts. -/
def publicityDeadline (act : Nat) : Nat := act + 30

end Law.Acts.Lei_24_2012.P007
