import Law.Common
import Law.Penal.Frames

/-!
# Lei 109/2009 (Lei do Cibercrime), batch 007: payment-card crimes, computer crimes, procedural
# measures, international cooperation, entry into force

## Articles formalized
* 3-A (contrafação de cartões): 3–12 years.
* 3-B (uso de cartões contrafeitos): n.º 1 1–5 y, n.º 2 2–8 y (valor consideravelmente elevado),
  n.º 3 3–12 y (de concerto com o contrafator).
* 3-E (aquisição de cartões/dados obtidos mediante crime informático): 1–5 y, only when obtained by a
  facto ilícito típico of arts. 4, 5, 6 or 7.
* 3-F (agravação por funcionário): minimum 2 years (a) or raised by one third (b).
* 4 (dano informático), 5 (sabotagem), 6 (acesso ilegítimo), 7 (interceção), 8 (reprodução de
  programa): every frame, the attempt rules and the complaint (queixa) rules.
* 8-A (atos não puníveis por interesse público de cibersegurança): cumulative conditions,
  forbidden practices, consent, 10-day deletion term.
* 12 and 22 (preservação expedita): validity of the order, competence, 3-month period, renewals
  up to one year.
* 15 (pesquisa): 30-day validity of the despacho, police search without authorization.
* 16 (apreensão): police seizure, 72-hour validation, personal data presented to the judge.
* 19 (ações encobertas): admissibility.
* 21 (ponto de contacto permanente): who acts on each request (urgency) and the notice to the MP.
* 32 (entrada em vigor): 30 days after publication (2009-09-15, DB header).

## Modelling choices and readings
* Durations in days with the `Law.Penal.Frames` convention (1 month = 30 d, 1 year = 360 d).
  A frame "até X" has `lo = 0` (general CP minimum); an alternative fine "ou pena de multa" with no
  limits is the CP art. 47 frame (`fineMin`–`fineMax`); "multa até N dias" has minimum `fineMin`.
* Judgment facts (intention, "valor elevado", "consideravelmente elevado", "funções sociais
  críticas", "proporcional", "urgência ou perigo na demora") are `Bool` inputs. CP art. 202 defines
  valor elevado / consideravelmente elevado only "para efeito do disposto nos artigos seguintes"
  of the CP, so it is not applied here.
* 3-B: when both n.º 2 and n.º 3 apply the text gives no order; the n.º 3 frame dominates the n.º 2
  frame in both limits (`b3_dominates_b2`), so taking n.º 3 is unambiguous.
* 4 n.ºs 4–5 and 5 n.ºs 4–5 speak of "dano causado" / "dano emergente da perturbação", so they are
  read as aggravating only the n.º 1 conduct, not the dissemination of tools (n.º 3 / n.º 2).
* 4 n.º 2 and 7 n.º 2 ("A tentativa é punível") sit between n.º 1 and the tools offence: whether
  they also cover the tools offence (max 3 years, where CP art. 23 would not punish the attempt)
  is a flag `wide`; `attempt4_readings_differ` shows the readings differ exactly there.
* 8-A n.º 2 (communication also to the national cybersecurity authority) is read as an added duty,
  not as an extra condition of non-punishability; n.º 5 ("igualmente") is read as covering the same
  crimes as n.º 1 (arts. 6 and 7).
* 12 n.º 5 / 22 n.º 7 "até ao limite máximo de um ano": read A = one year in total including the
  first order; read B = one year of renewals on top of the first order. `preservation_readings`.
* 12, 22: periods in calendar months.

## Findings
* `attempt6_n5_needs_complaint`: depends on the reading. Art. 6 n.º 6 says that «A tentativa é
  punível, salvo nos casos previstos nos n.os 2 e 3», which includes the attempt at the n.º 5 crime
  (1–5 years), and n.º 7 that «Nos casos previstos nos n.os 1, 4 e 6 o procedimento penal depende de
  queixa».
  - the cases of n.º 6 are all the attempts that it punishes: the attempt at the n.º 5 crime depends
    on a complaint and the completed crime does not;
  - n.º 7 only covers the attempt at the crimes that already depend on a complaint (n.ºs 1 and 4):
    the attempt at n.º 5 follows the completed crime. No defect.
  (Art. 4 n.ºs 2 and 6 give the same result for the n.º 5 crime under the `wide` reading of n.º 2.)

## Notes (not findings)
* 3-F a) cites "n.º 1 do artigo 3.º-C", but art. 3-C has no numbered paragraphs (harmless slip).
* 3-F a) for 1–5 frames gives 2–5 years, the same as the funcionário frame of art. 3 n.º 5
  (`f3_matches_art3_n5`).
* 5 n.º 3 is not redundant: without it CP art. 23 would make the attempt at n.º 2 punishable
  (`attempt5_n3_not_redundant`).
* 22 n.º 8 lets preservation last until the final decision on the assistance request, beyond the
  one-year limit of n.º 7; this is explicit, not a conflict.

## Left out
Definitions of conduct, technical forms of seizure (16 n.º 7), duplicate copy (16 n.º 8),
the professional-secret regimes (15 n.º 6, 16 n.ºs 5–6), contents of assistance (21 n.º 3 a)) and
the MP availability duty (21 n.º 5), which carry no decidable condition.
-/

namespace Law.Acts.Lei_109_2009.P007

open Law Law.Penal.Frames

/-- A penalty frame: prison `lo`–`hi` in days (`lo = 0`: general minimum) and an alternative
fine `fineLo`–`fineHi` in days (`fineHi = 0`: no alternative fine). -/
structure Pena where
  lo : Nat
  hi : Nat
  fineLo : Nat := 0
  fineHi : Nat := 0
  deriving DecidableEq, Repr

/-- CP art. 23 n.º 1 (`Law.Penal.Frames.attemptPunishable`) as a `Bool`. -/
def attemptCP (hi : Nat) : Bool := 3 * 360 < hi

theorem attemptCP_iff (hi : Nat) : attemptCP hi = true ↔ attemptPunishable hi := by
  unfold attemptCP attemptPunishable year; simp

/-- Prison only, `a`–`b` years. -/
def prison (a b : Nat) : Pena := ⟨a * year, b * year, 0, 0⟩

/-! ## Art. 3-A -/

/-- Source: Lei 109/2009 [corpo] art. 3-A (vigor 2021-12-24). Counterfeiting a payment card or
device with intent to deceive: 3 to 12 years. -/
def art3A (intencaoEngano contrafaz : Bool) : Option Pena :=
  if intencaoEngano && contrafaz then some (prison 3 12) else none

/-! ## Art. 3-B -/

structure Uso3B where
  intencao : Bool            -- prejuízo a outrem / benefício ilegítimo
  usa : Bool                 -- uses a counterfeit card or device
  consideravelmenteElevado : Bool
  concertoCom3A : Bool       -- acts de concerto with the agent of art. 3-A
  deriving DecidableEq, Repr

/-- Source: Lei 109/2009 [corpo] art. 3-B n.ºs 1–3 (vigor 2021-12-24). Use of counterfeit cards:
1–5 y; 2–8 y if the loss/benefit is consideravelmente elevado; 3–12 y in concert with the
counterfeiter (n.º 3 dominates n.º 2). -/
def art3B (u : Uso3B) : Option Pena :=
  if !(u.intencao && u.usa) then none
  else if u.concertoCom3A then some (prison 3 12)
  else if u.consideravelmenteElevado then some (prison 2 8)
  else some (prison 1 5)

/-- The n.º 3 frame dominates the n.º 2 frame in both limits, so the precedence chosen when both
apply is the only one that does not lower either limit. -/
theorem b3_dominates_b2 : (prison 2 8).lo ≤ (prison 3 12).lo ∧ (prison 2 8).hi ≤ (prison 3 12).hi := by
  decide

/-! ## Art. 3-E -/

inductive Objeto3E | dados | dispositivo
  deriving DecidableEq, Repr

/-- Source: Lei 109/2009 [corpo] art. 3-E a)–b) (vigor 2021-12-24). Acquiring, holding, trading…
card data (a) or a card/device (b) obtained by a facto ilícito típico of arts. 4, 5, 6 or 7, with
intent of loss/benefit: 1–5 years. -/
def art3E (intencao conduta : Bool) (_objeto : Objeto3E) (artigoOrigem : Nat) : Option Pena :=
  if intencao && conduta && artigoOrigem ∈ [4, 5, 6, 7] then some (prison 1 5) else none

/-- A card obtained by falsidade informática (art. 3) is outside art. 3-E. -/
theorem art3E_not_from_art3 (i c : Bool) (o : Objeto3E) : art3E i c o 3 = none := by
  unfold art3E; cases i <;> cases c <;> simp

/-! ## Art. 3-F -/

inductive Facto3F | a3A | b3Bn1 | b3Bn2 | b3Bn3 | c3C | d3D | e3E
  deriving DecidableEq, Repr

/-- Base frames of arts. 3-A to 3-E. Arts. 3-C and 3-D are outside the batch.
Source: Lei 109/2009 [corpo] art. 3-C (vigor 2021-12-24). Acquisition of counterfeit cards: 1–5 y.
Source: Lei 109/2009 [corpo] art. 3-D (vigor 2021-12-24). Preparatory acts of counterfeiting: 1–5 y. -/
def base3F : Facto3F → Pena
  | .a3A => prison 3 12
  | .b3Bn1 => prison 1 5
  | .b3Bn2 => prison 2 8
  | .b3Bn3 => prison 3 12
  | .c3C => prison 1 5
  | .d3D => prison 1 5
  | .e3E => prison 1 5

/-- Alínea a) of art. 3-F applies to these facts; alínea b) to the others. -/
def alineaA3F : Facto3F → Bool
  | .b3Bn1 | .c3C | .d3D | .e3E => true
  | _ => false

/-- Source: Lei 109/2009 [corpo] art. 3-F a)–b) (vigor 2021-12-24). Facts committed by a
funcionário in the exercise of functions: minimum 2 years (a) or raised by one third (b); the
maximum is unchanged. -/
def art3F (funcionario : Bool) (f : Facto3F) : Pena :=
  let p := base3F f
  if !funcionario then p
  else if alineaA3F f then { p with lo := 2 * year }
  else { p with lo := p.lo + p.lo / 3 }

/-- The aggravation strictly raises the minimum and keeps every frame non-empty. -/
theorem f3_raises_and_coherent (f : Facto3F) :
    (base3F f).lo < (art3F true f).lo ∧ (art3F true f).lo ≤ (art3F true f).hi := by
  cases f <;> decide

/-- The aggravation preserves the order of the minima between the facts. -/
theorem f3_order_preserved (f g : Facto3F) (h : (base3F f).lo ≤ (base3F g).lo) :
    (art3F true f).lo ≤ (art3F true g).lo := by
  cases f <;> cases g <;> revert h <;> decide

/-- Source: Lei 109/2009 [corpo] art. 3 n.º 5 (vigor 2021-12-24). Falsidade informática by a
funcionário: 2–5 years. -/
def art3n5 : Pena := prison 2 5

theorem f3_matches_art3_n5 : art3F true .b3Bn1 = art3n5 ∧ art3F true .e3E = art3n5 := by decide

/-! ## Art. 4 -/

inductive Conduta4 | dano | ferramentas
  deriving DecidableEq, Repr

inductive Valor | normal | elevado | consideravelmenteElevado
  deriving DecidableEq, Repr

/-- Source: Lei 109/2009 [corpo] art. 4 n.ºs 1, 3, 4, 5 (vigor 1900-01-01). Damage to data: up to
3 y or fine; same for the tools (n.º 3); valor elevado: up to 5 y or fine up to 600 days;
consideravelmente elevado: 1–10 y. -/
def art4 (c : Conduta4) (v : Valor) : Pena :=
  match c, v with
  | .ferramentas, _ => ⟨0, 3 * year, fineMin, fineMax⟩
  | .dano, .normal => ⟨0, 3 * year, fineMin, fineMax⟩
  | .dano, .elevado => ⟨0, 5 * year, fineMin, 600⟩
  | .dano, .consideravelmenteElevado => prison 1 10

/-- Source: Lei 109/2009 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Attempt: punishable for the
damage crime; for the tools crime only under the `wide` reading (else CP art. 23). -/
def attempt4 (wide : Bool) (c : Conduta4) (v : Valor) : Bool :=
  match c with
  | .dano => true
  | .ferramentas => wide || attemptCP (art4 c v).hi

theorem attempt4_readings_differ (c : Conduta4) (v : Valor) :
    attempt4 true c v ≠ attempt4 false c v ↔ c = .ferramentas := by
  cases c <;> cases v <;> simp [attempt4, art4, attemptCP, year]

/-- Source: Lei 109/2009 [corpo] art. 4 n.º 6 (vigor 1900-01-01). Complaint needed for n.ºs 1, 2
(attempt) and 4; not for n.º 3 (tools) nor n.º 5. Under the `wide` reading of n.º 2 every attempt
is a case of n.º 2. -/
def queixa4 (wide : Bool) (c : Conduta4) (v : Valor) (tentativa : Bool) : Bool :=
  if tentativa && attempt4 wide c v && (c == .dano || wide) then true
  else match c, v with
    | .dano, .normal | .dano, .elevado => true
    | _, _ => false

theorem queixa4_n5_wide_anomaly :
    queixa4 true .dano .consideravelmenteElevado true = true ∧
    queixa4 true .dano .consideravelmenteElevado false = false := by decide

/-! ## Art. 5 -/

inductive Conduta5 | perturbacao | ferramentas
  deriving DecidableEq, Repr

/-- Source: Lei 109/2009 [corpo] art. 5 n.ºs 1, 2, 4, 5 (vigor 1900-01-01). Sabotage: up to 5 y or
fine up to 600 days (also for tools, n.º 2); valor elevado: 1–5 y; consideravelmente elevado or a
serious/lasting hit on a system supporting critical social functions: 1–10 y. -/
def art5 (c : Conduta5) (v : Valor) (funcoesCriticas : Bool) : Pena :=
  match c with
  | .ferramentas => ⟨0, 5 * year, fineMin, 600⟩
  | .perturbacao =>
    if v == .consideravelmenteElevado || funcoesCriticas then prison 1 10
    else if v == .elevado then prison 1 5
    else ⟨0, 5 * year, fineMin, 600⟩

/-- Source: Lei 109/2009 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Attempt not punishable for the
tools crime; otherwise CP art. 23. -/
def attempt5 (c : Conduta5) (v : Valor) (fc : Bool) : Bool :=
  match c with
  | .ferramentas => false
  | .perturbacao => attemptCP (art5 c v fc).hi

/-- Without n.º 3, CP art. 23 would punish the attempt at the n.º 2 crime (max 5 years). -/
theorem attempt5_n3_not_redundant (v : Valor) (fc : Bool) :
    attemptPunishable (art5 .ferramentas v fc).hi ∧ attempt5 .ferramentas v fc = false := by
  refine ⟨(attemptCP_iff _).1 ?_, rfl⟩
  simp [art5, attemptCP, year]

theorem attempt5_perturbacao (v : Valor) (fc : Bool) : attempt5 .perturbacao v fc = true := by
  cases v <;> cases fc <;> simp [attempt5, art5, attemptCP, prison, year]

/-! ## Art. 6 -/

structure Facto6 where
  acesso : Bool                 -- true: access (n.º 1); false: dissemination of tools (n.º 2)
  ferramentasDadosPagamento : Bool -- n.º 3
  violaSeguranca : Bool         -- n.º 4 a)
  obtemDadosPagamento : Bool    -- n.º 4 b)
  segredo : Bool                -- n.º 5 a)
  beneficioConsiderElevado : Bool -- n.º 5 b)
  deriving DecidableEq, Repr

/-- Number (n.º) of art. 6 whose frame applies. -/
def caso6 (f : Facto6) : Nat :=
  if f.acesso then
    if f.segredo || f.beneficioConsiderElevado then 5
    else if f.violaSeguranca || f.obtemDadosPagamento then 4 else 1
  else if f.ferramentasDadosPagamento then 3 else 2

/-- Source: Lei 109/2009 [corpo] art. 6 n.ºs 1–5 (vigor 2021-12-24). Up to 1 y or 120 days
(n.ºs 1, 2); up to 2 y or 240 days (n.º 3); up to 3 y or fine (n.º 4); 1–5 y (n.º 5). -/
def art6 (f : Facto6) : Pena :=
  match caso6 f with
  | 5 => prison 1 5
  | 4 => ⟨0, 3 * year, fineMin, fineMax⟩
  | 3 => ⟨0, 2 * year, fineMin, 240⟩
  | _ => ⟨0, 1 * year, fineMin, 120⟩

/-- Source: Lei 109/2009 [corpo] art. 6 n.º 6 (vigor 2021-12-24). Attempt punishable except in
n.ºs 2 and 3. -/
def attempt6 (f : Facto6) : Bool := caso6 f != 2 && caso6 f != 3

/-- Source: Lei 109/2009 [corpo] art. 6 n.º 7 (vigor 2021-12-24). Complaint needed in n.ºs 1, 4
and 6 (the punishable attempts). -/
def queixa6 (f : Facto6) (tentativa : Bool) : Bool :=
  if tentativa then attempt6 f else caso6 f == 1 || caso6 f == 4

/-- Finding that depends on the reading: if the cases of art. 6 n.º 6 are all the punishable
attempts, the attempt at the n.º 5 crime depends on a complaint and the completed crime does not. No
defect if n.º 7 only covers the attempt at the crimes that already depend on one. -/
theorem attempt6_n5_needs_complaint (f : Facto6) (h : caso6 f = 5) :
    attempt6 f = true ∧ queixa6 f true = true ∧ queixa6 f false = false := by
  simp [attempt6, queixa6, h]

/-- The n.º 5 crime is the only consummated access crime prosecuted without complaint. -/
theorem queixa6_public_cases (f : Facto6) :
    queixa6 f false = false ↔ caso6 f = 2 ∨ caso6 f = 3 ∨ caso6 f = 5 := by
  obtain ⟨a, b, c, d, e, g⟩ := f
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases g <;> simp [queixa6, caso6]

/-! ## Arts. 7 and 8 -/

/-- Source: Lei 109/2009 [corpo] art. 7 n.ºs 1, 3 (vigor 1900-01-01). Interception and its tools:
up to 3 years or fine. -/
def art7 : Pena := ⟨0, 3 * year, fineMin, fineMax⟩

/-- Source: Lei 109/2009 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Attempt: punishable for the
interception; for the tools (n.º 3) only under the `wide` reading. -/
def attempt7 (wide interceptacao : Bool) : Bool := interceptacao || wide

/-- Source: Lei 109/2009 [corpo] art. 8 n.ºs 1–3 (vigor 1900-01-01). Reproduction of a protected
program or of a semiconductor topography: up to 3 years or fine; attempt punishable. -/
def art8 : Pena × Bool := (⟨0, 3 * year, fineMin, fineMax⟩, true)

/-- Arts. 7 and 8 make punishable attempts that CP art. 23 would not (max exactly 3 years). -/
theorem art7_8_attempt_exception : ¬ attemptPunishable art7.hi ∧ ¬ attemptPunishable art8.1.hi := by
  unfold attemptPunishable art7 art8 year; decide

/-! ## Art. 8-A -/

inductive PraticaVedada | dos | engenhariaSocial | phishing | rouboPasswords | eliminacaoDados
  | danosSistema | malware
  deriving DecidableEq, Repr

structure Investigacao where
  crime : Nat                 -- article of the crime (6 or 7 for the exemption)
  intencaoUnica : Bool        -- n.º 1 a)
  semVantagemEconomica : Bool -- n.º 1 b)
  comunicouImediatamente : Bool -- n.º 1 c)
  proporcional : Bool         -- n.º 1 d) i)–iii), apart from the n.º 3 list
  semViolacaoDados : Bool     -- n.º 1 e)
  praticas : List PraticaVedada -- practices used (n.º 3)
  consentimento : Bool        -- n.º 5
  deriving DecidableEq, Repr

/-- Source: Lei 109/2009 [corpo] art. 8-A n.ºs 1, 3, 5 (vigor 2026-04-03). Facts of arts. 6 and 7
are not punishable if a)–e) hold cumulatively (a forbidden practice of n.º 3 excludes
proportionality), or with the owner's/administrator's consent. -/
def naoPunivel8A (i : Investigacao) : Bool :=
  (i.crime == 6 || i.crime == 7) &&
  ((i.intencaoUnica && i.semVantagemEconomica && i.comunicouImediatamente &&
      (i.proporcional && i.praticas.isEmpty) && i.semViolacaoDados) || i.consentimento)

theorem naoPunivel8A_only_6_7 (i : Investigacao) (h : naoPunivel8A i = true) :
    i.crime = 6 ∨ i.crime = 7 := by
  unfold naoPunivel8A at h
  cases h6 : (i.crime == 6) <;> cases h7 : (i.crime == 7) <;> simp_all

theorem naoPunivel8A_forbidden_needs_consent (i : Investigacao) (p : PraticaVedada)
    (hp : p ∈ i.praticas) (h : naoPunivel8A i = true) : i.consentimento = true := by
  have hne : i.praticas.isEmpty = false := by
    cases hl : i.praticas with
    | nil => simp [hl] at hp
    | cons _ _ => rfl
  unfold naoPunivel8A at h
  simp [hne] at h
  exact h.2

/-- Source: Lei 109/2009 [corpo] art. 8-A n.º 4 (vigor 2026-04-03). Communicated data must be
deleted within 10 days from the correction of the vulnerability. -/
def prazoEliminacao8A (corrigida : Date) : Date := corrigida.addDays 10

/-! ## Arts. 12 and 22 — expedited preservation -/

inductive Autor | autoridadeJudiciaria | policia
  deriving DecidableEq, Repr

structure OrdemPreservacao where
  natureza : Bool
  origemDestinoConhecidos : Bool
  origemDestinoIndicados : Bool
  meses : Nat
  deriving DecidableEq, Repr

/-- Source: Lei 109/2009 [corpo] art. 12 n.º 3 (vigor 1900-01-01). The order states, on pain of
nullity, the nature of the data, origin/destination if known, and a period of at most 3 months. -/
def ordemValida12 (o : OrdemPreservacao) : Bool :=
  o.natureza && (!o.origemDestinoConhecidos || o.origemDestinoIndicados) && 0 < o.meses && o.meses ≤ 3

/-- Source: Lei 109/2009 [corpo] art. 12 n.ºs 1–2 (vigor 1900-01-01). The judicial authority
orders; the police may order with authorization or in urgency (then with immediate notice and the
CPP art. 253 report). Returns (may order, notice due). -/
def competencia12 (a : Autor) (autorizada urgencia : Bool) : Bool × Bool :=
  match a with
  | .autoridadeJudiciaria => (true, false)
  | .policia => (autorizada || urgencia, !autorizada && urgencia)

/-- Source: Lei 109/2009 [corpo] art. 12 n.º 5 (vigor 1900-01-01). Renewals by periods of at most
3 months up to one year: `inicial` is the first period, `renov` the renewals. `totalIncluiInicial`
selects reading A (one year in total) or B (one year of renewals). -/
def cadeiaValida12 (totalIncluiInicial : Bool) (inicial : Nat) (renov : List Nat) : Bool :=
  0 < inicial && inicial ≤ 3 && renov.all (fun m => 0 < m && m ≤ 3) &&
  (if totalIncluiInicial then inicial + renov.sum ≤ 12 else renov.sum ≤ 12)

/-- Reading A caps the whole preservation at 12 months; reading B allows 15. -/
theorem preservation_readings :
    cadeiaValida12 true 3 [3, 3, 3] = true ∧ cadeiaValida12 true 3 [3, 3, 3, 3] = false ∧
    cadeiaValida12 false 3 [3, 3, 3, 3] = true := by decide

theorem preservation_A_le_12 (i : Nat) (r : List Nat) (h : cadeiaValida12 true i r = true) :
    i + r.sum ≤ 12 := by
  unfold cadeiaValida12 at h; simp at h; omega

structure Pedido22 where
  autoridade : Bool
  infracaoFactos : Bool
  dadosRelacao : Bool
  identificacao : Bool
  necessidade : Bool
  intencaoPedidoAuxilio : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 109/2009 [corpo] art. 22 n.ºs 1–2 (vigor 1900-01-01). A foreign preservation
request must specify a)–f) and concern a crime within art. 11. -/
def pedidoCompleto22 (crimeArt11 : Bool) (p : Pedido22) : Bool :=
  crimeArt11 && p.autoridade && p.infracaoFactos && p.dadosRelacao && p.identificacao &&
  p.necessidade && p.intencaoPedidoAuxilio

/-- Source: Lei 109/2009 [corpo] art. 22 n.ºs 3–7 (vigor 1900-01-01). The order (by the judicial
authority, or by the PJ with authorization or in urgency) is valid under the same three
requirements and the same 3-month / one-year limits as art. 12. -/
def ordemValida22 (a : Autor) (autorizada urgencia : Bool) (o : OrdemPreservacao)
    (totalIncluiInicial : Bool) (renov : List Nat) : Bool :=
  (competencia12 a autorizada urgencia).1 && ordemValida12 o &&
  cadeiaValida12 totalIncluiInicial o.meses renov

/-- Source: Lei 109/2009 [corpo] art. 22 n.º 9 (vigor 1900-01-01). Preserved data may be supplied
only to the judicial authority executing the assistance request or to the authority that issued
the order. -/
def destinatarioAdmitido22 (executaPedido emitiuOrdem : Bool) : Bool := executaPedido || emitiuOrdem

/-! ## Art. 15 — search -/

/-- Source: Lei 109/2009 [corpo] art. 15 n.º 2 (vigor 1900-01-01). The despacho is valid for at
most 30 days, on pain of nullity (day of the despacho = day 0). -/
def despachoValido15 (despacho execucao : Date) : Bool :=
  despacho.toDays ≤ execucao.toDays && execucao.toDays ≤ despacho.toDays + 30

/-- Source: Lei 109/2009 [corpo] art. 15 n.ºs 3–4 (vigor 1900-01-01). The police may search without
authorization with documented consent (a), or in terrorism / violent / highly organized crime with
well-founded signs of an imminent crime gravely endangering life or integrity (b); in case b) the
search is null unless immediately communicated for validation. -/
def pesquisaPolicialValida15 (consentimentoDocumentado catalogo iminente comunicada : Bool) : Bool :=
  consentimentoDocumentado || (catalogo && iminente && comunicada)

/-! ## Art. 16 — seizure -/

/-- Source: Lei 109/2009 [corpo] art. 16 n.ºs 2–4 (vigor 1900-01-01). Police seizure without prior
authorization only in a lawful art. 15 search or in urgency; validated by the judicial authority
within 72 hours; data revealing personal or intimate data must be presented to the judge, on pain
of nullity. -/
def apreensaoPolicialValida16 (pesquisaLegitima urgencia : Bool) (horasAteValidacao : Nat)
    (dadosPessoais apresentadoJuiz : Bool) : Bool :=
  (pesquisaLegitima || urgencia) && horasAteValidacao ≤ 72 && (!dadosPessoais || apresentadoJuiz)

/-! ## Art. 19 — undercover actions -/

/-- Source: Lei 109/2009 [corpo] art. 19 n.º 1 (vigor 2021-12-24). Admissible in the inquérito for
crimes of this law (a), or crimes committed through a computer system with maximum above 5 years,
or (if intentional) in the listed catalogue (b). `maxDias` is the frame maximum in days. -/
def acaoEncoberta19 (inquerito crimeDestaLei viaSistema : Bool) (maxDias : Nat)
    (doloso catalogo : Bool) : Bool :=
  inquerito && (crimeDestaLei || (viaSistema && (decide (5 * year < maxDias) || (doloso && catalogo))))

/-- A crime through a computer system with a maximum of exactly 5 years, outside the catalogue and
this law, is excluded; every crime of this law is included, even art. 6 n.º 1 (max 1 year). -/
theorem acaoEncoberta19_threshold :
    acaoEncoberta19 true false true (5 * year) true false = false ∧
    acaoEncoberta19 true true false (art6 ⟨true, false, false, false, false, false⟩).hi false false
      = true := by decide

/-! ## Art. 21 — permanent contact point -/

inductive Medida21 | preservacao | prova | localizacao
  deriving DecidableEq, Repr

/-- Source: Lei 109/2009 [corpo] art. 21 n.ºs 3 b)–e), 4 (vigor 1900-01-01). In urgency the PJ
executes the measure itself and must give immediate notice to the MP with the CPP art. 253 report;
otherwise it transmits the request to the MP. Returns (PJ acts, notice to MP, transmitted to MP). -/
def pontoContacto21 (_m : Medida21) (urgencia : Bool) : Bool × Bool × Bool :=
  if urgencia then (true, true, false) else (false, false, true)

theorem pontoContacto21_notice (m : Medida21) (u : Bool) :
    (pontoContacto21 m u).1 = true → (pontoContacto21 m u).2.1 = true := by
  cases u <;> simp [pontoContacto21]

/-! ## Art. 32 — entry into force -/

/-- Publication date (Diário da República n.º 179/2009, Série I de 2009-09-15, DB header). -/
def publicacao : Date := ⟨2009, 9, 15⟩

/-- Source: Lei 109/2009 [corpo] art. 32 (vigor 1900-01-01). In force 30 days after publication. -/
def entradaEmVigor : Date := publicacao.addDays 30

theorem entradaEmVigor_eq : entradaEmVigor = ⟨2009, 10, 15⟩ := by decide +kernel

end Law.Acts.Lei_109_2009.P007
