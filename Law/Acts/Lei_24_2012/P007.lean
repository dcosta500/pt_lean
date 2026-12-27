import Law.Prazos.Auxiliares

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
* Counting. The act has no counting rule of its own.
  - The periods of administrative entities (arts 11 n.º 4, 22 n.º 9, 38 n.º 4, 40, 43 and 46 of the
    annex, art. 6 n.º 3 of the act) are in working days (CPA art. 87): `cpaEnd calendario false`
    over day numbers (`Date.toDays`), which is `fimDiasUteis`.
  - The communications and publications of the foundations, their adaptation and request for
    confirmation (art. 6), the fixed date of art. 9 n.º 5 and the request of art. 21 n.º 2 are in
    consecutive days or months, and an end on a Sunday or holiday passes to the next working day
    (Código Civil, arts 279 e) and 296): `fimDoPrazo`, `passaFim`.
  - The term of a foundation, the mandates and the ten years of art. 58 n.º 5 are durations: they do
    not pass, and they are over only after their last day.
  - Regional and municipal holidays are not in the calendar.
* The entry into force of the act (needed by art. 6) is not in the DB text read here: it is a
  parameter `eiv`.
* Judgment criteria ("influência dominante" inputs aside, "especial significado" a) and b), "atividade relevante",
  "meios adequados", "excecional impacto e relevo sociais", "fim esgotado", "ordem pública") are `Bool` inputs.
* Art. 4 n.º 2: "afetação exclusiva ou maioritária" of the initial financial assets is read as public contributions
  strictly above half of the total; "maioria dos titulares" as strictly more than half of the board.
* Art. 4 n.º 1 b)/c): when all founders are public, b) and c) both fit literally (c) says "em conjunto ou não com
  pessoas de direito privado"). The text gives no criterion; we take the form of creation as an input (`publicLawAct`)
  and prove the overlap (`tipos_b_c_sobrepoem`). Note, not a finding: in practice the form of creation decides.
* Art. 6 n.º 8: the excluded entities (`excludedN8`) are outside n.ºs 1 to 7. In private foundations
  the founder's will prevails over the law where contrary to it (n.º 1 and n.º 4, final part), so
  `adaptedOn` is the adaptation required, which leaves that out.
* Art. 9 n.º 5: "até ao dia 30 de abril" is read as 30 April of the year after the financial year
  reported on. Art. 9 n.º 8: the economic year is the calendar year. It bans funding in the year
  after the breach in any case, and at any other time from the day of the breach until the day it
  ends; on that day the breach no longer lasts.
* Art. 10 n.º 2: in a tie the "regime mais favorável" is the 75 % ceiling (`empate_servicos`). Art. 10 n.º 5
  compares the average personnel costs with the average annual income over the period of the status (equivalently,
  totals with totals); the text does not say which income is the reference for an average. A breach
  revokes "o referido estatuto", so nothing is revoked in a foundation that does not have it.
* Art. 11 n.º 5: the approval is tacit after the last day of the period with no decision. The other
  reading, of CPA art. 130 n.º 2, still accepts a notification sent on the first working day after
  the period; the module has the day of the decision, not that of the notification.
* Art. 13: votes are counted over the full membership. With the regional representative of n.º 2
  there are six members and a vote can tie (`conselho_seis_empate`), which the president's casting
  vote solves. Five cannot tie when all vote (`conselho_cinco_sem_empate`); with one absent they
  can, and the text gives no casting vote for that.
* Art. 13-A n.º 3: an attempt takes the coima of the completed offence, especially attenuated (DL
  433/1982 art. 13 n.º 2), which halves both limits (art. 18 n.º 3).
* Art. 13-A n.º 5: the 50/50 split is kept exact (in half-cents), since the statute does not round.
* Art. 21 n.º 2: the 180 days are consecutive, because they run before there is a procedure. The
  other reading counts working days (CPA art. 87): for an institution on 3 March 2026 the last day
  is then 17 November, not 31 August.
* Arts 40 n.º 4, 43 n.º 4 and 46 n.º 4: the opinion period runs from the day the recognition entity
  asks for the opinion ("solicita"); art. 40 n.º 6 alone counts "da apresentação do pedido de
  reconhecimento". The other reading counts all of them from the request for recognition.
* Art. 58 n.º 5: "por mais de 10 anos" is passed only after the day ten years after taking office
  (`overTerm`). Service is read as continuous: separate periods are not added up.

## Findings
* `ensinoSuperior_parecer_apos_decisao`: depends on the reading. Art. 46 n.º 4 gives the Ministério
  da Educação e Ciência up to 180 days to send its binding opinion on the recognition of a
  higher-education foundation, and n.º 5 makes the missing opinion a ground for refusal. Art. 22
  n.º 9 requires the final decision within 90 days of the request (the simplified procedure is
  excluded by art. 22 n.º 6 a)). Art. 45 n.º 2 (read from the DB, outside the batch) applies the
  previous chapter to these foundations «com as especificidades da presente secção». Art. 46 sets no
  decision period of its own.
  - The 90 days of art. 22 n.º 9 still apply (both periods in working days): an opinion can be on
    time (e.g. sent on the last day of its period) and not be there at the decision deadline,
    however early it was asked for. The periods of arts 40 and 43 fit within the 90 days when the
    opinion is asked for by the 45th working day after the request (`parecer_40_43_dentro_prazo`).
  - The 180 days of art. 46 n.º 4 are one of the "especificidades" and displace the 90 days: the
    decision waits for the opinion. No defect. No theorem encodes this reading.

## Notes (not findings)
* Arts 24 and 25 are printed as in force in the DB text of Lei 24/2012, but Lei 36/2021 [decreto]
  art. 19 m) says "São revogados: [...] O n.º 3 do artigo 10.º e os artigos 24.º e 25.º da Lei n.º
  24/2012, de 9 de julho", from 1 July 2021 (art. 20 n.º 1: "A presente lei entra em vigor em 1 de
  julho de 2021"). The consolidation shows only the revocation of art. 10 n.º 3. `upRequirements`,
  `mayApplyForUP`, `grantUP`, `upExpiryYear` and `upCeases` are the law up to 30 June 2021. The
  current regime is the lei-quadro do estatuto de utilidade pública annexed to Lei 36/2021 (whose
  [decreto] art. 17 n.º 2 keeps the procedures pending on 1 July 2021 outside it, save its art. 18).
* Art. 58 n.º 4 a) bars companies more than 10 % owned by board members (jointly), b) companies in which one member
  with family holds "não inferior a 10 %". At exactly 10 % the answer depends on whether one member or several hold
  it (`dez_por_cento_um_vs_varios`). Both alíneas bar, so there is no conflict; the threshold wording differs.
* Art. 13-A has vigor 2002-01-01 in the DB, before the act itself (2012): a DB artefact.
* Art. 6 refers to fundações "já criadas, em processo de reconhecimento e reconhecidas": the transitional deadlines
  have long expired; formalized anyway because they have a trigger and a sanction.

## Left out
Lists of documents of art. 22 n.º 2/4, 25 n.º 3, 38 n.º 2/3, 43 n.º 3 (no decidable content beyond the dispensation of
22 n.º 7), the qualification by the Conselho Consultivo that prevails in case of doubt (art. 4
n.º 3, art. 10 n.º 4) and the requalification of art. 4 n.º 4, the competence rules
(Primeiro-Ministro with delegation; SGPCM), art. 9 n.º 4/6/7 (content of reports and
other regimes by reference), art. 53 n.º 2 a)-e) (internal competence), art. 58 n.º 7 and art. 61 n.º 4 (references).
-/

namespace Law.Acts.Lei_24_2012.P007

open Law
open Law.Prazos (addMonths passaFim fimDoPrazo calendario cpaEnd addC addC_add addC_ge
  addC_mono_k addC_mono_s roll_ge roll_le roll_mono)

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

/-- Last day for the recognition services to notify applicants with pending requests: 60 working
days after entry into force (day numbers).

Source: Lei 24/2012 [decreto] art. 6 n.º 3 (vigor 1900-01-01). -/
def notifyDeadline (eiv : Nat) : Nat := cpaEnd calendario false eiv 60

/-- Last day of the six months to adapt or to ask for confirmation, passed from a Sunday or holiday.

Source: Lei 24/2012 [decreto] art. 6 n.º 4, 5, 6 e 7 (vigor 1900-01-01). -/
def adaptDeadline (eiv : Date) : Date := passaFim (addMonths eiv 6)

/-- Six months from Friday, 13 July 2012, end on a Sunday. -/
example : adaptDeadline ⟨2012, 7, 13⟩ = ⟨2013, 1, 14⟩ := by decide +kernel

structure Existing where
  kind : FType
  /-- Holds public-utility status (n.º 4) and whether administratively attributed (n.º 7). -/
  hasUP : Bool
  upAdministrative : Bool
  /-- Created by decree-law: adaptation by decree-law instead (n.º 5). -/
  createdByDL : Bool
  /-- One of the entities of n.º 8, to which n.ºs 1 to 7 do not apply. -/
  excludedN8 : Bool
  /-- Date it adapted name, statutes and organs (n.º 4), date it requested confirmation of the status (n.º 7). -/
  adaptedOn : Option Date
  confirmationRequestedOn : Option Date

def onTime (o : Option Date) (dl : Date) : Bool :=
  match o with
  | some d => decide (d ≤ dl)
  | none => false

/-- The public-utility status lapses after the six months if a private foundation did not adapt
(n.º 4, DL-created ones excepted by n.º 5), or if a private or public private-law foundation with
administratively attributed status did not ask for confirmation (n.º 7). Not for those of n.º 8.

Source: Lei 24/2012 [decreto] art. 6 n.º 4, 7 e 8 (vigor 1900-01-01). -/
def upLapses (e : Existing) (eiv today : Date) : Bool :=
  let dl := adaptDeadline eiv
  !e.excludedN8 && decide (dl < today) && e.hasUP &&
    ((e.kind = .privada && !e.createdByDL && !onTime e.adaptedOn dl) ||
     ((e.kind = .privada || e.kind = .publicaDireitoPrivado) && e.upAdministrative &&
       !onTime e.confirmationRequestedOn dl))

/-- Whether the law prevails over a point of the statutes: after the period, over the unrevised
statutes of the foundations of n.º 4; DL-created ones keep theirs until the adapting decree-law.
In private ones the founder's will prevails; those of n.º 8 are outside.

Source: Lei 24/2012 [decreto] art. 6 n.º 1, 4, 5, 6 e 8 (vigor 1900-01-01). -/
def lawPrevailsOverStatutes (e : Existing) (eiv today : Date)
    (adaptingDLInForce contraryToFounder : Bool) : Bool :=
  !e.excludedN8 && !(e.kind = .privada && contraryToFounder) &&
    (if e.createdByDL then adaptingDLInForce
     else decide (adaptDeadline eiv < today) &&
       ((e.kind = .privada && e.hasUP) || e.kind != .privada) &&
       !onTime e.adaptedOn (adaptDeadline eiv))

/-- A public private-law foundation that did not ask for confirmation, on 1 February 2013: the
status lapses, but not that of an entity of n.º 8. -/
example : [false, true].map (fun excluded => upLapses
    ⟨.publicaDireitoPrivado, true, true, false, excluded, none, none⟩
    ⟨2012, 7, 14⟩ ⟨2013, 2, 1⟩) = [true, false] := by
  decide +kernel

/-- Public foundations are bound to adapt but no lapse attaches to a public-law foundation's failure. -/
theorem publicaDP_nunca_caduca (e : Existing) (h : e.kind = .publicaDireitoPublico) (eiv t : Date) :
    upLapses e eiv t = false := by
  simp [upLapses, h]

/-- Source: Lei 24/2012 [decreto] art. 6 n.º 9 (vigor 1900-01-01). The FCT, I. P. is exempt from art. 8 n.º 1 of the
framework law. -/
def art8n1Applies (isFCT : Bool) : Bool := !isFCT

/-! ## Art. 9 — transparency -/

/-- Last day of the 30 days to communicate the composition of the organs (from designation or
change) and to send the annual reports (from their approval).

Source: Lei 24/2012 [anexo] art. 9 n.º 1 a) e b) (vigor 2022-01-01). -/
def communicationDeadline (event : Date) : Date := fimDoPrazo event 30

/-- The annual report of the financial year `fy` is approved by 30 April of the following year.

Source: Lei 24/2012 [anexo] art. 9 n.º 5 (vigor 2022-01-01). -/
def approvalOnTime (fy : Nat) (approval : Date) : Bool :=
  decide (approval ≤ passaFim ⟨fy + 1, 4, 30⟩)

/-- Last day to make the annual information public: 30 days after the approval.

Source: Lei 24/2012 [anexo] art. 9 n.º 5 (vigor 2022-01-01). -/
def publicationDeadline (approval : Date) : Date := fimDoPrazo approval 30

/-- Ends that pass: an event of 27 February 2026; the accounts of 2027, whose 30 April is a Sunday
followed by a holiday; an approval of 1 April 2026. -/
example : communicationDeadline ⟨2026, 2, 27⟩ = ⟨2026, 3, 30⟩ ∧
    [2, 3].map (fun d => approvalOnTime 2027 ⟨2028, 5, d⟩) = [true, false] ∧
    publicationDeadline ⟨2026, 4, 1⟩ = ⟨2026, 5, 2⟩ := by
  decide +kernel

/-- Source: Lei 24/2012 [anexo] art. 9 n.º 2 e 3 (vigor 2022-01-01). Extra website information for private
foundations with public-utility status and public ones (n.º 2); legal certification of accounts (n.º 1 c)) only if
the DL 36-A/2011 art. 12 n.º 1-2 criteria are met (n.º 3, criteria an input). -/
def extraInfoRequired (kind : FType) (hasUP : Bool) : Bool := kind != .privada || hasUP
def certificationRequired (meetsCriteria : Bool) : Bool := meetsCriteria

/-- Funding ban on the day `request`, for a breach that occurred on `breach` and ended on `curedOn`:
in the economic year after the breach, and while it lasts.

Source: Lei 24/2012 [anexo] art. 9 n.º 8 (vigor 2022-01-01). -/
def fundingBanned (breach : Date) (curedOn : Option Date) (request : Date) : Bool :=
  request.y == breach.y + 1 ||
    (decide (breach ≤ request) && !curedOn.any fun c => decide (c ≤ request))

/-- Curing the breach, even in its own year, does not avoid the ban in the next one. -/
theorem cura_nao_evita_ano_seguinte (breach request : Date) (curedOn : Option Date)
    (h : request.y = breach.y + 1) : fundingBanned breach curedOn request = true := by
  simp [fundingBanned, h]

/-- A breach of May 2024 ended on 15 September 2026 still bars a request of March 2026. -/
example : [⟨2026, 3, 2⟩, ⟨2026, 9, 15⟩].map
    (fundingBanned ⟨2024, 5, 2⟩ (some ⟨2026, 9, 15⟩)) = [true, false] := by
  decide +kernel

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

/-- A breach over the status period (totals, i.e. averages) is a ground to revoke the status or to
refuse its renewal, unless the competent entity, on a reasoned request and a favourable Conselho
Consultivo opinion, decides otherwise given exceptional social impact.

Source: Lei 24/2012 [anexo] art. 10 n.º 5 e 6 (vigor 2022-01-01). -/
def revoked (kind : FType) (hasUP : Bool) (totPersonnel totIncome totGrants totServices : Nat)
    (requested exceptionalImpact favourableOpinion entityWaives : Bool) : Bool :=
  hasUP && !withinCeiling kind hasUP totPersonnel totIncome (activityOf totGrants totServices) &&
    !(requested && exceptionalImpact && favourableOpinion && entityWaives)

/-- A public foundation over the ceiling has a status to lose only if it has the status. -/
example : [true, false].map (fun hasUP =>
    revoked .publicaDireitoPublico hasUP 80 100 1 0 false false false false) = [true, false] := by
  decide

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

/-- Last day of the 45 working days for the final decision on the sale (day numbers); without one,
the approval is tacit.

Source: Lei 24/2012 [anexo] art. 11 n.º 4 e 5 (vigor 2022-01-01). -/
def authDecisionDeadline (entry : Nat) : Nat := cpaEnd calendario false entry 45

/-- Last day of the 30 working days to prepare the case and submit it for decision.

Source: Lei 24/2012 [anexo] art. 11 n.º 4 (vigor 2022-01-01). -/
def authInstructionDeadline (entry : Nat) : Nat := cpaEnd calendario false entry 30

def authStatus (entry today : Nat) (decision : Option (Nat × Bool)) : Option Bool :=
  match decision with
  | some (d, ok) => if d ≤ authDecisionDeadline entry ∧ d ≤ today then some ok
      else if today > authDecisionDeadline entry then some true else none
  | none => if today > authDecisionDeadline entry then some true else none

/-- A late refusal does not undo the tacit approval. -/
theorem recusa_tardia_ineficaz (e t d : Nat) (hd : authDecisionDeadline e < d)
    (ht : authDecisionDeadline e < t) : authStatus e t (some (d, false)) = some true := by
  simp only [authStatus]
  rw [if_neg (by omega), if_pos (by omega)]

/-- A request of 2 March 2026 is tacitly approved from 7 May, not from 17 April. -/
example : [⟨2026, 4, 17⟩, ⟨2026, 5, 6⟩, ⟨2026, 5, 7⟩].map (fun today : Date =>
    authStatus (Date.toDays ⟨2026, 3, 2⟩) today.toDays none) = [none, none, some true] := by
  decide +kernel

/-- Exactly 20 % is not "superior a 20 %". -/
theorem vinte_por_cento_exato (p : Nat) : specialSignificance false false (p) (5 * p) = false := by
  simp [specialSignificance]; omega

/-! ## Art. 13 — Conselho Consultivo -/

/-- Source: Lei 24/2012 [anexo] art. 13 n.º 1 e 2 (vigor 2022-01-01). Five members (three personalities, one of
whom presides, plus Finance and Solidarity representatives), plus a regional representative when foundations seated in
an autonomous region are on the agenda; the president then has the casting vote. -/
def members (regional : Bool) : Nat := 3 + 2 + (if regional then 1 else 0)

/-- Majority of the full membership, with the president's casting vote in a tie of six.

Source: Lei 24/2012 [anexo] art. 13 n.º 2 (vigor 2022-01-01). -/
def passes (regional : Bool) (yes : Nat) (presidentYes : Bool) : Bool :=
  if 2 * yes > members regional then true
  else if regional && 2 * yes == members regional then presidentYes else false

theorem conselho_cinco_sem_empate (yes : Nat) : 2 * yes ≠ members false := by simp [members]; omega
theorem conselho_seis_empate : 2 * 3 = members true := by decide

/-- Five-year non-renewable mandate, which ends only when the new members take office (so it may
run longer than five years).

Source: Lei 24/2012 [anexo] art. 13 n.º 4 (vigor 2022-01-01). -/
def mandateEnd (start : Date) (newMembersTakeOffice : Date) : Date :=
  if newMembersTakeOffice < addMonths start 60 then addMonths start 60
  else newMembersTakeOffice

/-- A mandate that starts on 29 February 2028 completes its five years on 28 February 2033. -/
example : mandateEnd ⟨2028, 2, 29⟩ ⟨2028, 3, 1⟩ = ⟨2033, 2, 28⟩ := by decide +kernel
def mayBeReappointed (servedBefore : Bool) : Bool := !servedBefore

/-! ## Art. 13-A — coima -/

/-- Source: Lei 24/2012 [anexo] art. 13-A n.º 1 (vigor 2002-01-01). Coima frame in cents: 50–1000 € for natural
persons, 500–10 000 € for legal persons. -/
def coimaFrame (legalPerson : Bool) : Nat × Nat := if legalPerson then (50000, 1000000) else (5000, 100000)

/-- Frame of the attempt, in cents: the limits of the completed offence, halved (DL 433/1982 art.
13 n.º 2 and art. 18 n.º 3).

Source: Lei 24/2012 [anexo] art. 13-A n.º 1 e 3 (vigor 2002-01-01). -/
def attemptCoimaFrame (legalPerson : Bool) : Nat × Nat :=
  ((coimaFrame legalPerson).1 / 2, (coimaFrame legalPerson).2 / 2)

/-- Not punishable while the 180-day period of art. 21 n.º 2 runs, nor while a request filed
within it awaits decision; the attempt is punishable.

Source: Lei 24/2012 [anexo] art. 13-A n.º 2 e 3 (vigor 2002-01-01). -/
def punishable (improperUse attempt : Bool) (institution today : Date) (requested : Option Date)
    (decided : Bool) : Bool :=
  (improperUse || attempt) &&
    !(decide (today ≤ fimDoPrazo institution 180) ||
      requested.any fun r => decide (r ≤ fimDoPrazo institution 180) && !decided)

/-- A request filed after the last day gives no protection, even while it is pending. -/
theorem pedido_tardio_sem_protecao (institution today filed : Date)
    (hf : fimDoPrazo institution 180 < filed) (ht : fimDoPrazo institution 180 < today) :
    punishable true false institution today (some filed) false = true := by
  have h1 : ¬ today ≤ fimDoPrazo institution 180 := Nat.not_le.mpr ht
  have h2 : ¬ filed ≤ fimDoPrazo institution 180 := Nat.not_le.mpr hf
  simp [punishable, h1, h2]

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

/-- Legitimacy to request the recognition of a private foundation, within 180 days of its
institution (or ex officio by the competent entity); the end passes from a Sunday or holiday.

Source: Lei 24/2012 [anexo] art. 21 n.º 1 e 2 (vigor 1900-01-01). -/
def requestAdmissible (r : Requester) (institution filed : Date) : Bool :=
  r != .other && decide (filed ≤ fimDoPrazo institution 180)

/-- Instituted on 3 March 2026: the 180th day is Sunday, 30 August, so Monday the 31st is still in
time. In working days, the other reading, the end would be 17 November. -/
example : [⟨2026, 8, 31⟩, ⟨2026, 9, 1⟩].map (fun day : Date =>
      (requestAdmissible .founderOrHeir ⟨2026, 3, 3⟩ day,
        punishable true false ⟨2026, 3, 3⟩ day none false)) = [(true, false), (false, true)] ∧
    cpaEnd calendario false (Date.toDays ⟨2026, 3, 3⟩) 180 = Date.toDays ⟨2026, 11, 17⟩ := by
  decide +kernel

/-! ## Art. 22 — recognition request -/

/-- Source: Lei 24/2012 [anexo] art. 22 n.º 6 (vigor 2022-01-01). Cumulative conditions of the simplified procedure. -/
def simplifiedAvailable (onlyPrivateFounders ipssPurpose cooperationPurpose higherEdPurpose cashOnly modelStatutes :
    Bool) : Bool :=
  onlyPrivateFounders && !ipssPurpose && !cooperationPurpose && !higherEdPurpose && cashOnly && modelStatutes

/-- Last day for the final decision (day numbers): 90 working days (normal procedure) or 30
(simplified) from the request.

Source: Lei 24/2012 [anexo] art. 22 n.º 9 (vigor 2022-01-01). -/
def recognitionDecisionDeadline (entry : Nat) (simplified : Bool) : Nat :=
  cpaEnd calendario false entry (if simplified then 30 else 90)

/-- Source: Lei 24/2012 [anexo] art. 22 n.º 3 e 7 (vigor 2022-01-01). Sufficient endowment presumed at or above the
portaria value (parameter), except for higher-education foundations, which may be asked for more; the simplified
procedure dispenses elements g) and i) of n.º 2. -/
def endowmentPresumed (higherEd : Bool) (patrimony portariaValue : Nat) : Bool :=
  !higherEd && decide (patrimony ≥ portariaValue)
def elementRequired (simplified : Bool) (alinea : Char) : Bool := !(simplified && (alinea == 'g' || alinea == 'i'))

/-! ## Art. 24 and 25 — public-utility status -/

/-- Cumulative requirements of the status. In force up to 30 June 2021 (revoked by Lei 36/2021).

Source: Lei 24/2012 [anexo] art. 24 n.º 1 (vigor 1900-01-01). -/
def upRequirements (relevantActivity regularStatutes noMainCompetition adequateMeans : Bool) : Bool :=
  relevantActivity && regularStatutes && noMainCompetition && adequateMeans

/-- A private foundation may apply after three years of effective relevant operation, or right
after recognition if the majority founder(s) have the status. In force up to 30 June 2021.

Source: Lei 24/2012 [anexo] art. 24 n.º 2 (vigor 1900-01-01). -/
def mayApplyForUP (yearsOperating : Nat) (majorityFounderHasUP recognized : Bool) : Bool :=
  recognized && (decide (yearsOperating ≥ 3) || majorityFounderHasUP)

/-- The request is refused if a requirement of art. 24 is missing. In force up to 30 June 2021.

Source: Lei 24/2012 [anexo] art. 25 n.º 4 (vigor 1900-01-01). -/
def grantUP (meetsReqs : Bool) : Bool := meetsReqs

/-- The administrative status lasts five years, renewable for equal successive periods on request.
In force up to 30 June 2021.

Source: Lei 24/2012 [anexo] art. 25 n.º 5 (vigor 1900-01-01). -/
def upExpiryYear (grantYear renewals : Nat) : Nat := grantYear + 5 * (renewals + 1)

/-- Causes of cessation: extinction, lapse, decision on loss of a requirement, serious or repeated
breach of duties. In force up to 30 June 2021.

Source: Lei 24/2012 [anexo] art. 25 n.º 6 (vigor 1900-01-01). -/
def upCeases (extinct lapsed lostRequirement seriousBreach : Bool) : Bool :=
  extinct || lapsed || lostRequirement || seriousBreach

/-! ## Art. 35 — extinction -/

/-- Extinction by operation of law: term run out (only after its last day; day numbers), other
cause in the act of institution, or closure of insolvency without admissible continuation.

Source: Lei 24/2012 [anexo] art. 35 n.º 1 (vigor 2022-01-01). -/
def extinctByLaw (temporary : Bool) (termEnd today : Nat)
    (otherCause insolvencyClosed continuationAdmissible : Bool) : Bool :=
  (temporary && decide (termEnd < today)) || otherCause ||
    (insolvencyClosed && !continuationAdmissible)

/-- A term that ends on 10 March 2026 extinguishes the foundation from the 11th. -/
example : [10, 11].map (fun d => extinctByLaw true (Date.toDays ⟨2026, 3, 10⟩)
    (Date.toDays ⟨2026, 3, d⟩) false false false) = [false, true] := by
  decide +kernel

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

/-- Last day for the decision on amendment of statutes, transformation or extinction of a private
foundation: 60 working days from the request (day numbers).

Source: Lei 24/2012 [anexo] art. 38 n.º 4 (vigor 1900-01-01). -/
def changeDecisionDeadline (entry : Nat) : Nat := cpaEnd calendario false entry 60

/-- A request of 2 March 2026: 45 working days end on 6 May, 90 on 10 July and 60 on 27 May. -/
example : [authDecisionDeadline, fun d => recognitionDecisionDeadline d false,
      changeDecisionDeadline].map (fun deadline => deadline (Date.toDays ⟨2026, 3, 2⟩)) =
    [Date.toDays ⟨2026, 5, 6⟩, Date.toDays ⟨2026, 7, 10⟩, Date.toDays ⟨2026, 5, 27⟩] := by
  decide +kernel

/-! ## Arts 40, 43, 46 — recognition of special foundations -/

/-- Last day for the social security services to send the file with their definitive opinion: 45
working days from the request for recognition, or 60 for health or education foundations.

Source: Lei 24/2012 [anexo] art. 40 n.º 6 (vigor 2015-10-10). -/
def opinion40Deadline (entry : Nat) (healthOrEducation : Bool) : Nat :=
  cpaEnd calendario false entry (if healthOrEducation then 60 else 45)

/-- Opinion on a foundation that is to be an IPSS: 45 working days from the day it is asked for.

Source: Lei 24/2012 [anexo] art. 40 n.º 4 (vigor 2015-10-10). -/
def ipssOpinion40Deadline (asked : Nat) : Nat := cpaEnd calendario false asked 45

/-- Binding Health or Education opinion: 15 working days from the day it is asked for.

Source: Lei 24/2012 [anexo] art. 40 n.º 5 (vigor 2015-10-10). -/
def sectoralOpinion40Deadline (asked : Nat) : Nat := cpaEnd calendario false asked 15

/-- Development cooperation: Foreign Affairs opinion, 45 working days from the day it is asked for.

Source: Lei 24/2012 [anexo] art. 43 n.º 4 (vigor 2015-10-10). -/
def opinion43Deadline (asked : Nat) : Nat := cpaEnd calendario false asked 45

/-- Higher education: Education opinion, 180 working days from the day it is asked for.

Source: Lei 24/2012 [anexo] art. 46 n.º 4 (vigor 2015-10-10). -/
def opinion46Deadline (asked : Nat) : Nat := cpaEnd calendario false asked 180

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

/-- The periods of arts 40 and 43 end within the 90 working days of art. 22 n.º 9: that of art. 40
n.º 6 always, those of n.º 4 if the opinion is asked for by the 45th working day. -/
theorem parecer_40_43_dentro_prazo (entry asked : Nat) (healthOrEducation : Bool)
    (h : asked ≤ addC calendario.biz entry 45) :
    opinion40Deadline entry healthOrEducation ≤ recognitionDecisionDeadline entry false ∧
    ipssOpinion40Deadline asked ≤ recognitionDecisionDeadline entry false ∧
    opinion43Deadline asked ≤ recognitionDecisionDeadline entry false := by
  have h45 : addC calendario.biz asked 45 ≤ addC calendario.biz entry 90 := by
    rw [show (90 : Nat) = 45 + 45 from rfl, addC_add]
    exact addC_mono_s _ h 45
  have h40 : addC calendario.biz entry (if healthOrEducation then 60 else 45) ≤
      addC calendario.biz entry 90 :=
    addC_mono_k _ _ (by split <;> omega)
  simp only [opinion40Deadline, ipssOpinion40Deadline, opinion43Deadline,
    recognitionDecisionDeadline, cpaEnd, Bool.false_eq_true, ↓reduceIte]
  exact ⟨roll_mono _ h40, roll_mono _ h45, roll_mono _ h45⟩

/-- Asked for on the 46th working day, the opinion is due after the decision. -/
example : [6, 7].map (fun d => decide (opinion43Deadline (Date.toDays ⟨2026, 5, d⟩) ≤
    recognitionDecisionDeadline (Date.toDays ⟨2026, 3, 2⟩) false)) = [true, false] := by
  decide +kernel

/-- Finding that depends on the reading: a MEC opinion sent on the last day of the period of art.
46 n.º 4 is on time. If the 90 days of art. 22 n.º 9 still apply, it is missing at the decision
deadline, which art. 46 n.º 5 makes a ground for refusal. If the 180 days displace them (art. 45
n.º 2), there is no defect. -/
theorem ensinoSuperior_parecer_apos_decisao (entry asked : Nat) (h : entry ≤ asked) :
    recognitionDecisionDeadline entry false < opinion46Deadline asked ∧
    refusalGround (some (opinion46Deadline asked))
      (recognitionDecisionDeadline entry false) true = true := by
  have late : recognitionDecisionDeadline entry false < opinion46Deadline asked := by
    simp only [recognitionDecisionDeadline, opinion46Deadline, cpaEnd, Bool.false_eq_true,
      ↓reduceIte]
    have h1 := roll_le calendario.opn (addC calendario.biz entry 90)
    have h2 := addC_ge calendario.biz (addC calendario.biz entry 90) 90
    have h3 : addC calendario.biz (addC calendario.biz entry 90) 90 ≤
        addC calendario.biz asked 180 := by
      rw [← addC_add]
      exact addC_mono_s _ h 180
    have h4 := roll_ge calendario.opn (addC calendario.biz asked 180)
    simp only [Law.Prazos.W] at h1
    omega
  exact ⟨late, by simp [refusalGround, late]⟩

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

/-- A board member (and, adapted, direction and supervisory members) breaches the rules by other
activities in or contracts after office with the foundation or entities it supports, by voting
despite an interest, or by serving more than these years.

Source: Lei 24/2012 [anexo] art. 58 n.º 2, 3, 5 e 6 (vigor 2015-10-10). -/
def maxYearsInOffice : Nat := 10

/-- In office since `start`, more than ten years have passed on `today`.

Source: Lei 24/2012 [anexo] art. 58 n.º 5 (vigor 2015-10-10). -/
def overTerm (start today : Date) : Bool :=
  decide (addMonths start (12 * maxYearsInOffice) < today)

/-- In office since 10 March 2016: not over on 10 March 2026, over the next day. -/
example : [⟨2026, 3, 10⟩, ⟨2026, 3, 11⟩, ⟨2026, 9, 10⟩].map (overTerm ⟨2016, 3, 10⟩) =
    [false, true, true] := by
  decide +kernel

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
def sanctions (start today : Date) (breach58_2to4 : Bool) : Sanctions :=
  { mandateLapses := overTerm start today
    actsNull := breach58_2to4
    dismissed := breach58_2to4
    disqualificationYears := if breach58_2to4 then 5 else 0
    mustRefund := breach58_2to4 }

/-! ## Art. 61 — publicity -/

/-- Last day of the 30 days to communicate to the Presidência do Conselho de Ministros changes of
statutes or purposes, merger or extinction, changes of funders, changes in the organs, and the
annual report and accounts.

Source: Lei 24/2012 [anexo] art. 61 n.º 1 e 2 (vigor 2015-10-10). -/
def publicityDeadline (event : Date) : Date := fimDoPrazo event 30

/-- A change of 27 February 2026: the 30th day is a Sunday. -/
example : publicityDeadline ⟨2026, 2, 27⟩ = ⟨2026, 3, 30⟩ := by decide +kernel

end Law.Acts.Lei_24_2012.P007
