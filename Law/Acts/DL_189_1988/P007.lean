import Law.Common
import Law.Prazos.Counting

/-!
# DL 189/88 (independent electricity production): public goods, expropriation, authorisation, technical
# connection rules, reversion, and the Regulamento in anexo I (interconnection point, licences, caducity,
# connection power)

## Articles formalized
* [decreto] art. 3 (who may use public goods and request expropriation; municipal capital participation),
  art. 4 (35-year affectation, periodic payment, who bears the justa indemnização and who is paid),
  art. 7 (authorisation required; the alíneas that the DB prints, split at 1 MVA apparent power),
  art. 12 (power factor: asynchronous ≥ 0,85 inductive at horas cheias/ponta; synchronous 0,8 ind. – 0,8 cap.),
  art. 14 (protections; reconnection only 3 min after restoration, voltage ≥ 80 %, 15 s between generators),
  art. 15 (asynchronous connection: transient drop 5 % / 2 %, one wind connection per minute, 90 % / 95 %
  synchronous speed split at 500 kVA, anti-self-excitation device),
  art. 16 n.º 2 (synchronous ≤ 500 kVA connected as asynchronous, at most two seconds),
  art. 27 n.os 2–3 (reversion to the municipality after abandonment or more than five years idle; one year to resume).
* [anexo] art. 1 (competence split at 1 MW), art. 2 (60 days for the grid operator to give the information),
  art. 5 (30 days to disagree, 60 days for the DGE, reservation lapses after 120 days), art. 6 (vistoria and
  licence: DRME up to 10 MW, DGE above; hydro preconditions), art. 7 (18 / 6 months caducity, extension),
  art. 8 (connection power limits 4 % / 8 % / 5 % of minimum short-circuit power, 100 kW, 2000 kW, 4500 kW;
  delta winding; 30 / 45-day procedure; case-by-case agreement).

## Modelling choices and readings
* Day periods are compared on `Date.toDays` (start day excluded, as `t + n`); month and year periods use
  `Law.Prazos.addMonths` (corresponding day, clamped to month end). The decree gives no counting rule; this is a
  modelling choice. Business-day suspension is not applied.
* Percentages are compared exactly by cross-multiplication (`100 · x ≤ p · y`). Voltage drops are in milli-percent
  (`Law.Rate`, 5 % = 5000). Power factor is in thousandths (0,85 = 850) with an explicit inductive/capacitive tag.
* Art. 8 mixes units: the short-circuit power (apparent, kVA) and the connection power and the 100 / 2000 / 4500 "kW"
  are all taken as plain numbers in the same thousand-unit, as the text compares them directly.
* Art. 12 n.º 1 "não será inferior a 0,85 indutivo": a capacitive (over-compensated) power factor is read as
  compliant; only an inductive power factor below 0,85 breaches. Outside horas cheias/ponta there is no limit.
  Art. 12 n.º 2 "poderão manter" is read as a capability the synchronous generator must have.
* Art. 14 n.º 4 c) "intervalos de quinze segundos" and art. 15 n.º 3 "uma por minuto" are read as minimum gaps
  (≥ 15 s, ≥ 60 s) between consecutive (re)connections.
* Art. 4 n.º 2: the 35 years run from the cedência (when the payment is fixed). Art. 2 n.º 3: the 60 days run from
  the receipt of the request. Art. 5 n.º 3 a): absent disagreement the point is attributed when the 30-day window
  closes.
* Judgment calls and facts outside the text ("motivo não imputável", "abandonadas", "compreendidas nos limites do
  artigo 1.º", the n.º 9 agreement, the n.º 7 evaluation) are `Bool` inputs.

## Findings
None.

## Notes (not findings)
* Competence to authorise an installation: the DB prints two splits, [decreto] art. 7 n.º 2 a)/b) at
  «potência aparente instalada superior a 1 MVA» and [anexo] art. 1 n.º 1 a)/b) at «potência
  superior a 1 MW». They name different deciders for more than 1 MVA of apparent and at most 1 MW of
  active power (`competence_decreto_minister_anexo_dg_exists`, `competence_differ_iff`), never the
  other way round when active ≤ apparent (`competence_anexo_minister_implies_decreto_minister`). It
  was listed as a finding and is withdrawn: by art. 7 n.º 2 the authorisation «é concedida nos
  termos do Regulamento que consta do anexo I ao presente diploma», so art. 1 of the anexo decides,
  at 1 MW. The alíneas of art. 7 do not follow on from that sentence and look like a remnant of an
  earlier wording; art. 1 of the anexo is also the later text (vigor 2002-01-03, against
  1999-05-23).
* [anexo] art. 5 n.º 3 a) cites "artigo 7.º, n.º 1, alínea a)"; anexo art. 7 n.º 1 has no alíneas and concerns the
  18-month caducity. The rule (no disagreement ⇒ attribution) stands on its own words.
* [anexo] art. 5 n.º 4 refers to the water-use request "mencionado no n.º 3 do artigo 1.º", which is revoked. The
  request is still named in the text, so the 120-day lapse for hydro schemes is kept.
* [anexo] art. 8 n.º 7 refers to "a potência prevista no n.º 2" (the low-voltage limit) although the study procedure
  is evidently about points that cannot take the n.º 2 or n.º 3 limit; encoded generically (limit as input).
* [decreto] art. 4 n.º 2 says the payment is fixed "pela entidade pública que tenha suportado a justa indemnização",
  n.º 3 gives the competence to a joint despacho of two Ministers; and with n.º 4 (producer bears the indemnity) the
  literal payee "a seu favor" would be the producer itself (`art4_payee_self_when_producer_pays`). Read as: the
  amount reflects who bore the indemnity.
* [anexo] art. 8: the asynchronous limit never exceeds the synchronous one (`async_le_sync`); there is a cliff at
  a largest generator of 2000 kW (8 % → 5 %, `async_cliff_2000`); the 100 kW cap binds from 2500 kVA of
  short-circuit power (`lv_cap_binds`). Art. 15 n.º 4 has a similar cliff at 500 kVA (90 % → 95 %).
* [decreto] art. 16 n.º 1: the table of voltage/frequency/phase limits is "ver documento original" (missing); only
  n.º 2 is encoded.

## Left out
Art. 3 n.º 1 expropriation procedure (Código das Expropriações); art. 4 n.º 3 (competence); art. 7 n.º 2 first
sentence (reference to the Regulamento); art. 14 n.os 1–3 (protection duties, encoded only as `Bool` inputs);
art. 15 n.º 2 (auxiliary equipment, a permission); art. 16 n.º 1 (its table is missing from the DB);
art. 27 n.os 1, 4, 5; anexo art. 1 n.º 2 and art. 2 n.os 1–2 (content of the request); anexo art. 5 n.os 1, 5, 6;
anexo art. 8 n.º 1 (definition).
-/

namespace Law.Acts.DL_189_1988.P007

open Law Law.Date

/-! ## Decreto art. 3 and art. 4 — public goods, expropriation -/

/-- Source: DL 189/1988 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Producers under this decree or earlier
legislation may use public/private domain goods of the State or municipalities and request expropriation. -/
def mayUsePublicGoods (producerUnderThisDecree producerUnderEarlierLaw : Bool) : Bool :=
  producerUnderThisDecree || producerUnderEarlierLaw

/-- Source: DL 189/1988 [decreto] art. 3 n.º 2 (vigor 1900-01-01). A municipality may hold capital in a company
(with or without public majority) for the decree's purposes, by deliberation of the assembleia municipal on a
proposal of the câmara municipal. -/
def municipalParticipationOk (forDecreePurposes camaraProposal assembleiaDeliberation : Bool) : Bool :=
  forDecreePurposes && camaraProposal && assembleiaDeliberation

/-- Who bears the justa indemnização. -/
inductive Payer | publicEntity | producer
  deriving DecidableEq, Repr

/-- Source: DL 189/1988 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Electricity producers (this decree or earlier
legislation) may request expropriation of immovables or rights over them. -/
def mayRequestExpropriation (electricityProducer : Bool) (immovableOrRight : Bool) : Bool :=
  electricityProducer && immovableOrRight

/-- Source: DL 189/1988 [decreto] art. 4 n.º 2 (vigor 1900-01-01). The expropriated good is affected to the
requesting producer for 35 years (read: from the cedência). -/
def affectationEnd (cedencia : Date) : Date := Law.Prazos.addMonths cedencia (35 * 12)

/-- Source: DL 189/1988 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Literal payee of the periodic payment: the
entity that bore the justa indemnização ("a seu favor"); n.º 4 lets the producer bear it. -/
def payee (bore : Payer) : Payer := bore

/-- Source: DL 189/1988 [decreto] art. 4 n.º 4 (vigor 1900-01-01). The producer may bear the indemnity; the fact is
taken into account in fixing the periodic payment (flag passed to whoever fixes it). -/
def indemnityBorneByProducer (bore : Payer) : Bool := bore == .producer

theorem art4_payee_self_when_producer_pays :
    payee .producer = .producer ∧ indemnityBorneByProducer .producer = true := ⟨rfl, rfl⟩

theorem affectation_35_years (c : Date) (h : c.m = 5) : (affectationEnd c).y = c.y + 35 ∧ (affectationEnd c).m = 5 := by
  simp [affectationEnd, Law.Prazos.addMonths, h]

/-! ## Decreto art. 7 and anexo art. 1 — authorisation and competence -/

inductive Authority | minister | directorGeneral
  deriving DecidableEq, Repr

/-- Source: DL 189/1988 [decreto] art. 7 n.º 1, n.º 2 a) b) (vigor 1999-05-23). Every production
installation needs authorisation; the alíneas printed after n.º 2 name the Minister above 1 MVA of
installed apparent power and the director-general otherwise (power in kVA). N.º 2 itself refers to
the anexo: see `anexoAuthority`. -/
def decretoAuthority (apparentKVA : Nat) : Authority :=
  if apparentKVA > 1000 then .minister else .directorGeneral

/-- Source: DL 189/1988 [anexo] art. 1 n.º 1 a) b) (vigor 2002-01-03). The DGE instructs; Ministro da Economia
decides above 1 MW, director-geral da Energia up to 1 MW (power in kW). -/
def anexoAuthority (activeKW : Nat) : Authority :=
  if activeKW > 1000 then .minister else .directorGeneral

/-- Not a finding: art. 7 n.º 2 refers the authorisation to the anexo, whose split applies. At 1100
kVA and 900 kW (power factor ≈ 0,82) the alíneas printed under art. 7 name another decider. -/
theorem competence_decreto_minister_anexo_dg_exists :
    ∃ s p : Nat, p ≤ s ∧ decretoAuthority s = .minister ∧ anexoAuthority p = .directorGeneral :=
  ⟨1100, 900, by decide, by decide, by decide⟩

/-- The divergence is exactly the band apparent > 1 MVA, active ≤ 1 MW. -/
theorem competence_differ_iff (s p : Nat) (h : p ≤ s) :
    decretoAuthority s ≠ anexoAuthority p ↔ (1000 < s ∧ p ≤ 1000) := by
  unfold decretoAuthority anexoAuthority
  by_cases h1 : s > 1000 <;> by_cases h2 : p > 1000 <;> simp [h1, h2] <;> omega

theorem competence_anexo_minister_implies_decreto_minister (s p : Nat) (h : p ≤ s)
    (hm : anexoAuthority p = .minister) : decretoAuthority s = .minister := by
  unfold anexoAuthority at hm; unfold decretoAuthority
  by_cases h2 : p > 1000
  · simp [show s > 1000 by omega]
  · simp [h2] at hm

/-! ## Decreto art. 12 — power factor -/

inductive PFKind | indutivo | capacitivo
  deriving DecidableEq, Repr

/-- Source: DL 189/1988 [decreto] art. 12 n.º 1 (vigor 1995-11-29). Asynchronous generators: during horas cheias
and de ponta the power factor (thousandths) is not below 0,85 inductive (capacitors installed by the producer). -/
def asyncPFOk (peakOrFull : Bool) (pf : Nat) (k : PFKind) : Bool :=
  !peakOrFull || k == .capacitivo || 850 ≤ pf

/-- Source: DL 189/1988 [decreto] art. 12 n.º 2 (vigor 1995-11-29). Synchronous generators can hold a power factor
between 0,8 inductive and 0,8 capacitive. -/
def syncPFInRange (pf : Nat) (_k : PFKind) : Bool := 800 ≤ pf && pf ≤ 1000

/-- Any power factor the asynchronous rule accepts at peak (inductive side) is within the synchronous band. -/
theorem async_peak_within_sync (pf : Nat) (hpf : pf ≤ 1000)
    (h : asyncPFOk true pf .indutivo = true) :
    syncPFInRange pf .indutivo = true := by
  simp [asyncPFOk, syncPFInRange] at *; omega

/-! ## Decreto art. 14 — protections and reconnection -/

/-- Minimum gap between consecutive event times (seconds). -/
def gapsOk (g : Nat) : List Nat → Bool
  | a :: b :: rest => a + g ≤ b && gapsOk g (b :: rest)
  | _ => true

def lastOr : Nat → List Nat → Nat
  | a, [] => a
  | _, b :: l => lastOr b l

/-- Source: DL 189/1988 [decreto] art. 14 n.os 1–3 (vigor 1900-01-01). Required protections: fast disconnection on
faults; if the public grid uses automatic reclosing, coordinated disconnection; automatic disconnection when the
grid is cut from the primary network. -/
def protectionsOk (faultProtection gridHasReclosing reclosingCoordinated islandingProtection : Bool) : Bool :=
  faultProtection && (!gridHasReclosing || reclosingCoordinated) && islandingProtection

/-- Source: DL 189/1988 [decreto] art. 14 n.º 4 a) b) c) (vigor 1900-01-01). Reconnection after an islanding trip:
each generator `(t, v)` reconnects at `t` seconds after service restoration with grid voltage `v` (permille of
normal): `t ≥ 180`, `v ≥ 800`, and at least 15 s between successive generators. -/
def reconnectionOk (gens : List (Nat × Nat)) : Bool :=
  gens.all (fun (t, v) => 180 ≤ t && 800 ≤ v) && gapsOk 15 (gens.map Prod.fst)

theorem gaps_span (g a : Nat) (l : List Nat) (h : gapsOk g (a :: l) = true) :
    a + g * l.length ≤ lastOr a l := by
  induction l generalizing a with
  | nil => simp [lastOr]
  | cons b l ih =>
    simp only [gapsOk, Bool.and_eq_true, decide_eq_true_eq] at h
    have := ih b h.2
    simp only [lastOr, List.length_cons]
    rw [Nat.mul_succ]; omega

/-- With `n + 1` generators the last one reconnects no earlier than `180 + 15 n` seconds after restoration. -/
theorem reconnection_last_time (t v : Nat) (rest : List (Nat × Nat))
    (h : reconnectionOk ((t, v) :: rest) = true) :
    180 + 15 * rest.length ≤ lastOr t (rest.map Prod.fst) := by
  simp only [reconnectionOk, Bool.and_eq_true, List.all_cons, decide_eq_true_eq, List.map_cons] at h
  have := gaps_span 15 t _ h.2
  simp only [List.length_map] at this
  omega

/-! ## Decreto art. 15 and art. 16 — connection of generators -/

inductive PlantType | hydroOrThermal | wind
  deriving DecidableEq, Repr

/-- Source: DL 189/1988 [decreto] art. 15 n.º 1 a) b) (vigor 1900-01-01). Maximum transient voltage drop caused by
connecting an asynchronous generator, milli-percent: 5 % hydro/thermal, 2 % wind. -/
def maxDrop : PlantType → Rate
  | .hydroOrThermal => 5000
  | .wind => 2000

/-- Source: DL 189/1988 [decreto] art. 15 n.º 4 (vigor 1900-01-01). Minimum speed before connecting, percent of
synchronous speed: 90 % up to 500 kVA, 95 % above. -/
def minSpeedPct (kVA : Nat) : Nat := if kVA ≤ 500 then 90 else 95

/-- Source: DL 189/1988 [decreto] art. 15 n.os 1, 3, 4, 5 (vigor 1900-01-01). An asynchronous connection complies
when the drop (milli-percent) is within the limit (auxiliary equipment allowed, n.º 2), the speed (percent of
synchronous) is reached, wind connections are at least 60 s apart, and the anti-self-excitation device exists. -/
def asyncConnectionOk (pt : PlantType) (kVA : Nat) (drop : Rate) (speedPct : Nat)
    (windConnTimes : List Nat) (selfExcitationGuard : Bool) : Bool :=
  decide (drop ≤ maxDrop pt) && minSpeedPct kVA ≤ speedPct &&
  (pt != .wind || gapsOk 60 windConnTimes) && selfExcitationGuard

/-- Source: DL 189/1988 [decreto] art. 16 n.º 2 (vigor 1900-01-01). A synchronous generator of at most 500 kVA may
be connected as asynchronous if art. 15 is respected and asynchronous running lasts at most 2 s (in ms). -/
def syncAsAsyncOk (kVA : Nat) (art15Ok : Bool) (asyncRunMs : Nat) : Bool :=
  kVA ≤ 500 && art15Ok && asyncRunMs ≤ 2000

theorem wind_stricter (d : Rate) (h : d ≤ maxDrop .wind) : d ≤ maxDrop .hydroOrThermal := by
  simp only [maxDrop] at *; unfold Rate at *; omega

theorem speed_cliff_500 : minSpeedPct 500 = 90 ∧ minSpeedPct 501 = 95 := by decide

/-- Under art. 16 n.º 2 the speed threshold borrowed from art. 15 is always the 90 % one. -/
theorem syncAsAsync_speed (kVA ms : Nat) (b : Bool) (h : syncAsAsyncOk kVA b ms = true) :
    minSpeedPct kVA = 90 := by
  simp [syncAsAsyncOk] at h; simp [minSpeedPct, h.1.1]

/-! ## Decreto art. 27 — reversion of idle installations -/

/-- Recipient of a reverted installation. -/
inductive Recipient | soleMunicipality (m : String) | coOwnership (ms : List String) | none
  deriving DecidableEq, Repr

/-- Source: DL 189/1988 [decreto] art. 27 n.º 2 (vigor 1999-05-23). Installations using public/private domain
resources of the State or local authorities, within art. 1, that are abandoned or idle for more than five years
revert (with concessions, licences, rights) to the municipality of the site, or in co-ownership to the confining
municipalities if more than one. -/
def reversion (usesPublicResources withinArt1 abandoned : Bool) (idleSince today : Date)
    (municipalities : List String) : Recipient :=
  if usesPublicResources && withinArt1 &&
      (abandoned || decide (Law.Prazos.addMonths idleSince 60 < today)) then
    match municipalities with
    | [m] => .soleMunicipality m
    | [] => .none
    | ms => .coOwnership ms
  else .none

/-- Source: DL 189/1988 [decreto] art. 27 n.º 3 (vigor 1999-05-23). Third-party exploitation can be stopped only if
the municipality opts for direct exploitation (or through a company it holds); it then has one year to resume. -/
def resumeDeadline (optionDate : Date) : Date := Law.Prazos.addMonths optionDate 12

def mayStopThirdParty (municipalityOptsDirect : Bool) : Bool := municipalityOptsDirect

/-- Exactly five years idle is not enough ("por tempo superior a cinco anos"). -/
theorem five_years_exact_no_reversion :
    reversion true true false ⟨2010, 3, 1⟩ ⟨2015, 3, 1⟩ ["A"] = .none ∧
    reversion true true false ⟨2010, 3, 1⟩ ⟨2015, 3, 2⟩ ["A"] = .soleMunicipality "A" := by
  decide

/-! ## Anexo art. 2 and art. 5 — information and interconnection point -/

/-- Source: DL 189/1988 [anexo] art. 2 n.º 3 (vigor 1999-05-23). The grid operator has 60 days (read: from receipt
of the request) to give the information; after that, if not given, the promoter may ask the Ministro da Economia
to order it. -/
def mayAskMinister (requestReceived today : Date) (infoGiven : Bool) : Bool :=
  !infoGiven && decide (requestReceived.toDays + 60 < today.toDays)

/-- Source: DL 189/1988 [anexo] art. 5 n.º 2 (vigor 1999-05-23). The producer may disagree within 30 days of the
indication; the DGE then decides within 60 days. -/
def disagreementInTime (indication communication : Date) : Bool :=
  decide (communication.toDays ≤ indication.toDays + 30)

def dgeDecisionDeadline (communication : Date) : Nat := communication.toDays + 60

/-- Source: DL 189/1988 [anexo] art. 5 n.º 3 a) b) (vigor 1999-05-23). Day (as `toDays`) on which the point is
attributed: the end of the 30-day window absent (timely) disagreement, else the DGE decision. -/
def attributionDay (indication : Date) (disagreement : Option Date) (dgeDecision : Date) : Nat :=
  match disagreement with
  | some c => if disagreementInTime indication c then dgeDecision.toDays else indication.toDays + 30
  | none => indication.toDays + 30

/-- Source: DL 189/1988 [anexo] art. 5 n.º 4 (vigor 1999-05-23). The attribution reserves the point; the reservation
lapses if the water-use request (hydro) or the installation request (others) is not filed within 120 days. -/
def reservationLapsed (attribution : Nat) (filed : Option Date) (today : Date) : Bool :=
  match filed with
  | some f => decide (attribution + 120 < f.toDays)
  | none => decide (attribution + 120 < today.toDays)

/-- With a timely disagreement and a DGE decision within its deadline, a filing more than 210 days after the
indication always comes after the reservation has lapsed (30 + 60 + 120). -/
theorem reservation_horizon (ind c dec f : Date) (hc : disagreementInTime ind c = true)
    (hd : dec.toDays ≤ dgeDecisionDeadline c) (hf : ind.toDays + 210 < f.toDays) :
    reservationLapsed (attributionDay ind (some c) dec) (some f) f = true := by
  simp [disagreementInTime, dgeDecisionDeadline, attributionDay, reservationLapsed] at *
  rw [if_pos hc]; omega

/-! ## Anexo art. 6 and art. 7 — licence and caducity -/

inductive Body | drme | dge
  deriving DecidableEq, Repr

/-- Source: DL 189/1988 [anexo] art. 6 n.º 2 (vigor 2002-01-03). Vistoria: DRME up to 10 MW, DGE above (kW). -/
def vistoriaBody (kW : Nat) : Body := if kW ≤ 10000 then .drme else .dge

/-- Source: DL 189/1988 [anexo] art. 6 n.º 3 (vigor 2002-01-03). Licence: DRME up to 10 MW, DGE above (kW). -/
def licenceBody (kW : Nat) : Body := if kW ≤ 10000 then .drme else .dge

/-- Source: DL 189/1988 [anexo] art. 6 n.os 1, 4 a) b) (vigor 2002-01-03). Operation needs a licence preceded by a
vistoria; for hydro schemes also the DRAOT opinion before operation and the water-use alvará before the licence. -/
def mayOperate (hydro vistoria licence draotOpinion waterAlvara : Bool) : Bool :=
  vistoria && licence && (!hydro || (draotOpinion && waterAlvara))

theorem same_body (kW : Nat) : vistoriaBody kW = licenceBody kW := rfl

/-- Source: DL 189/1988 [anexo] art. 7 n.os 1, 3 (vigor 1999-05-23). The authorisation lapses if construction does
not start within 18 months of its notification, plus any extension granted when the delay is not imputable to the
producer. -/
def authorisationLapsed (notified : Date) (extensionMonths : Nat) (notImputable : Bool)
    (constructionStart : Option Date) (today : Date) : Bool :=
  let dl := Law.Prazos.addMonths notified (18 + (if notImputable then extensionMonths else 0))
  match constructionStart with
  | some s => decide (dl < s)
  | none => decide (dl < today)

/-- Source: DL 189/1988 [anexo] art. 7 n.os 2, 3 (vigor 1999-05-23). The exploitation licence lapses if operation
does not start within six months of its notification (extensible on the same terms). -/
def licenceLapsed (notified : Date) (extensionMonths : Nat) (notImputable : Bool)
    (operationStart : Option Date) (today : Date) : Bool :=
  let dl := Law.Prazos.addMonths notified (6 + (if notImputable then extensionMonths else 0))
  match operationStart with
  | some s => decide (dl < s)
  | none => decide (dl < today)

/-- An extension is worthless when the delay is imputable to the producer. -/
theorem extension_needs_non_imputability (n : Date) (e : Nat) (s : Option Date) (d : Date) :
    authorisationLapsed n e false s d = authorisationLapsed n 0 true s d := by
  simp [authorisationLapsed]

/-! ## Anexo art. 8 — connection power -/

inductive Level | low | medium | high | veryHigh
  deriving DecidableEq, Repr

inductive GenType | sync | async
  deriving DecidableEq, Repr

/-- Source: DL 189/1988 [anexo] art. 8 n.º 4 (vigor 1999-05-23). Generators with alternator/rectifier/inverter,
variable speed and voltage and power-factor control count as synchronous. -/
def effectiveType (declared : GenType) (altRectInv variableSpeed voltagePFControl : Bool) : GenType :=
  if altRectInv && variableSpeed && voltagePFControl then .sync else declared

/-- Source: DL 189/1988 [anexo] art. 8 n.os 2, 3 a) b) i) ii), 5 (vigor 1999-05-23). Connection-power limit check
(`scc` = minimum short-circuit power at the point, `largest` = largest generator, same unit): low voltage ≤ 4 % of
scc and ≤ 100; otherwise synchronous ≤ 8 %; asynchronous ≤ 8 % if largest ≤ 2000 and ≤ 5 % of scc, else ≤ 5 %, and
each asynchronous generator ≤ 4500. -/
def linkPowerOk (lv : Level) (g : GenType) (largest scc link : Nat) : Bool :=
  match lv with
  | .low => 100 * link ≤ 4 * scc && link ≤ 100
  | _ =>
    match g with
    | .sync => 100 * link ≤ 8 * scc
    | .async =>
      largest ≤ 4500 &&
      (if largest ≤ 2000 && 100 * largest ≤ 5 * scc then 100 * link ≤ 8 * scc else 100 * link ≤ 5 * scc)

/-- Source: DL 189/1988 [anexo] art. 8 n.os 6, 9 (vigor 1999-05-23). Medium/high/very-high voltage connections need
a transformer with a delta winding; above the limits only by case-by-case agreement (grid, producer, DGE). -/
def connectionAdmissible (lv : Level) (g : GenType) (largest scc link : Nat) (deltaWinding agreement : Bool) : Bool :=
  (lv == .low || deltaWinding) && (linkPowerOk lv g largest scc link || agreement)

/-- Source: DL 189/1988 [anexo] art. 8 n.os 7, 8 (vigor 1999-05-23). After receiving the operator's study the DGE
hears the producer within 30 days and decides within 45 days of the producer's reply (deadlines as `toDays`). -/
def hearingDeadline (studyReceived : Date) : Nat := studyReceived.toDays + 30
def decisionDeadline (replyReceived : Date) : Nat := replyReceived.toDays + 45

theorem async_le_sync (lv : Level) (largest scc link : Nat) (h : linkPowerOk lv .async largest scc link = true) :
    linkPowerOk lv .sync largest scc link = true := by
  cases lv
  · exact h
  all_goals
    simp only [linkPowerOk, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
    obtain ⟨_, h2⟩ := h
    split at h2 <;> simp_all <;> omega

theorem async_cliff_2000 :
    linkPowerOk .medium .async 2000 100000 8000 = true ∧
    linkPowerOk .medium .async 2001 100000 8000 = false ∧
    linkPowerOk .medium .async 2001 100000 5000 = true := by decide

/-- From 2500 of short-circuit power on, the low-voltage limit is the flat 100 cap; the 4 % no longer matters. -/
theorem lv_cap_binds (g : GenType) (largest scc link : Nat) (h : 2500 ≤ scc) :
    linkPowerOk .low g largest scc link = decide (link ≤ 100) := by
  simp only [linkPowerOk]
  by_cases hl : link ≤ 100 <;> simp [hl] <;> omega

end Law.Acts.DL_189_1988.P007
