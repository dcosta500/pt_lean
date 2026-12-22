import Law.Common
import Law.Eleicoes.PresidenteRegioes

/-!
# LO 1/2006 (Lei eleitoral da Assembleia Legislativa da Madeira) — batch 028

## Articles formalized
Text read from `data/dre.sqlite3`, `[decreto]`, vigor 1900-01-01:
* art. 157.º n.ºs 1–2: fraud by a polling-board member or a member of the assembleia de apuramento geral
  (prison 6 months – 2 years *and* fine 2 000 € – 10 000 €) → `art157`.
* art. 158.º n.ºs 1–2: obstruction of list delegates (prison 6 months – 2 years; if the offender is the
  president of the board, never less than 1 year) → `art158`.
* art. 159.º: president refusing a reclamação / protesto / contra protesto (prison up to 1 year and fine
  100 € – 500 €) → `art159`.
* art. 160.º: commander of the armed force failing to appear "nos casos previstos no n.º 3 do artigo
  101.º" (prison up to 1 year) → `art160Literal`, `art160Requisition`.
* art. 161.º: refusal / abandonment of polling-board duties without force majeure or just cause
  (fine 100 € – 2 000 €) → `art161`.
* art. 163.º: bad-faith reclamação etc. or manifestly unfounded appeal (fine 50 € – 1 000 €) → `art163`.
* art. 164.º: residual offence (fine 100 € – 1 000 €) "na falta de incriminação prevista nos artigos
  anteriores" → `art164`.
* art. 165.º: certificates a) and b) issued within three days of the request → `certOnTime`.
* art. 167.º n.ºs 1–2: deadlines involving public services end at the end of normal office hours; for
  art. 25.º the court registries are open 9:30–12:30 and 14:00–18:00 → `termInstant`, `art25Timely`.

## Modelling choices and readings
Penalty frames reuse `Pen` of `Law.Eleicoes.PresidenteRegioes` (prison in months, fines in
euros; `hi = 0` means no prison). "até 1 ano" takes the general minimum of 1 month (CP art. 41.º n.º 1,
`cpPrison`). Judgment elements ("dolosamente", "injustificadamente", "sem motivo aparente de força maior
ou justa causa", "má fé", "manifestamente infundado") are `Bool` inputs. Days are `Nat` day numbers,
instants are minutes (`day * 1440 + minute`).

## FINDINGS
* Art. 160.º punishes the commander who does not appear «nos casos previstos no n.º 3 do artigo
  101.º», but n.º 3 is the commander's intervention «por iniciativa própria». The president's power
  to «requisitar a presença de força armada» is n.º 2, so the reference has the wrong number. The
  Açores law (DL 267/1980 art. 155.º) cites the paragraph of the requisition, «n.º 2 do artigo
  96.º», and so does Lei 14/1979 art. 163.º (art. 94.º n.º 2); the number comes from DL 319-A/1976
  art. 151.º, whose art. 85.º n.º 3 is the requisition. Only the wrong reference is claimed. That a
  commander who ignores a requisition goes without prison is the literal result of the wrong number
  (`art160_literal_requisition_leaves_only_art164`, against `acores_requisition_prison`), which
  nobody would defend.

## Notes (not findings)
* Art. 158.º n.º 2 only raises the minimum (12 months); the maximum stays at 24 months
  (`president_obstruction_subframe`).
* The residual art. 164.º fine ceiling (1 000 €) is above art. 159.º's fine ceiling (500 €), but art. 159.º
  adds prison, so it is not milder overall.
* Art. 167.º n.º 2 removes 6 hours from the last day of art. 25.º (`art25_timely_iff`); a certificate for a
  candidacy (art. 165.º a)) is guaranteed in time only if requested by day E − 43 (`cert_safe_iff`).

## Left out
The general part (arts. 128.º–133.º) and art. 162.º, which are outside this batch.
-/

namespace Law.Acts.LO_1_2006.P028
open Law Law.Eleicoes.PresidenteRegioes

/-! ## Art. 157 — fraud by the board / the general counting assembly -/

/-- The acts listed in art. 157 n.º 1. -/
inductive FraudAct
  | falseDischarge   -- "apuser ou consentir que se aponha nota de descarga em eleitor que não votou"
  | omitDischarge    -- "não a apuser em eleitor que votou"
  | swapList         -- "trocar na leitura de boletins de voto a lista votada"
  | alterCount       -- "diminuir ou aditar votos a uma lista no apuramento"
  | otherFalsify     -- "por qualquer modo falsear a verdade da eleição"
  deriving DecidableEq, Repr

inductive Role
  | boardMember          -- "membro da mesa da assembleia ou secção de voto"
  | generalCountMember   -- "membro da assembleia de apuramento geral"
  | other
  deriving DecidableEq, Repr

/-- Source: LO 1/2006 [decreto] art. 157 n.º 1 (vigor 1900-01-01). "pena de prisão de 6 meses a 2 anos e
pena de multa de (euro) 2000 a (euro) 10000" (cumulative). -/
def fraudFrame : Pen := ⟨6, 24, 2000, 10000⟩

/-- Source: LO 1/2006 [decreto] art. 157 n.ºs 1–2 (vigor 1900-01-01). Board members (n.º 1) and members
of the general counting assembly (n.º 2) who wilfully commit a listed act. -/
def art157 (r : Role) (wilful : Bool) (act : Option FraudAct) : Option Pen :=
  match r, act with
  | .other, _ => none
  | _, none => none
  | _, some _ => if wilful then some fraudFrame else none

/-- N.º 2 extends exactly the same frame to the general counting assembly. -/
theorem art157_same_for_both (w : Bool) (a : Option FraudAct) :
    art157 .boardMember w a = art157 .generalCountMember w a := by
  cases a <;> rfl

/-! ## Art. 158 — obstruction of list delegates -/

/-- Source: LO 1/2006 [decreto] art. 158 n.ºs 1–2 (vigor 1900-01-01). "pena de prisão de 6 meses a 2
anos"; "Se se tratar do presidente da mesa, a pena de prisão não é, em qualquer caso, inferior a 1 ano". -/
def art158 (blocksEntryOrExit triesToOppose isPresident : Bool) : Option Pen :=
  if blocksEntryOrExit || triesToOppose then
    some (if isPresident then ⟨12, 24, 0, 0⟩ else ⟨6, 24, 0, 0⟩)
  else none

/-- The president's frame is a sub-frame of the base one: only the minimum rises. -/
theorem president_obstruction_subframe (b t : Bool) (h : (b || t) = true) :
    ∃ p q, art158 b t true = some p ∧ art158 b t false = some q ∧
      q.lo < p.lo ∧ p.hi = q.hi := by
  simp [art158, h]

/-! ## Art. 159 — refusal to receive complaints -/

/-- Source: LO 1/2006 [decreto] art. 159 (vigor 1900-01-01). "pena de prisão até 1 ano e pena de multa de
(euro) 100 a (euro) 500"; minimum prison from CP art. 41 n.º 1 (`cpPrison.lo`). Only the president of the
board, only when the refusal is unjustified. -/
def art159 (isPresident unjustifiedRefusal : Bool) : Option Pen :=
  if isPresident && unjustifiedRefusal then some ⟨cpPrison.lo, 12, 100, 500⟩ else none

/-! ## Art. 160 — non-appearance of the armed force (FINDING) -/

/-- The two cases in which an armed force may be present at a polling station (LO 1/2006 art. 101). -/
inductive ForceCase
  | requisition     -- art. 101 n.º 2: the president, after consulting the board, requisitions it
  | ownInitiative   -- art. 101 n.º 3: the commander intervenes on his own initiative
  deriving DecidableEq, Repr

/-- Source: LO 1/2006 [decreto] art. 101 n.ºs 2–3 (vigor 1900-01-01). n.º 2 "pode o presidente da mesa,
consultada esta, requisitar a presença de força armada"; n.º 3 "O comandante da força armada ... pode
intervir por iniciativa própria". The number of each case. -/
def art101Number : ForceCase → Nat
  | .requisition => 2
  | .ownInitiative => 3

def upToOneYear : Pen := ⟨cpPrison.lo, 12, 0, 0⟩

/-- Source: LO 1/2006 [decreto] art. 160 (vigor 1900-01-01). Literal reading: "nos casos previstos no
n.º 3 do artigo 101.º ... pena de prisão até 1 ano se injustificadamente não comparecer". -/
def art160Literal (c : ForceCase) (presenceNeeded unjustifiedAbsence : Bool) : Option Pen :=
  if art101Number c = 3 && presenceNeeded && unjustifiedAbsence then some upToOneYear else none

/-- Source: LO 1/2006 [decreto] art. 160 (vigor 1900-01-01). Corrected reading (reference to the
requisition of art. 101 n.º 2, as in the Açores and AR laws). -/
def art160Requisition (c : ForceCase) (presenceNeeded unjustifiedAbsence : Bool) : Option Pen :=
  if art101Number c = 2 && presenceNeeded && unjustifiedAbsence then some upToOneYear else none

/-- Source: DL 267/1980 [decreto] art. 155 (vigor 2006-09-01) "nos casos previstos no n.º 2 do artigo
96.º ... pena de prisão até 1 ano"; art. 96 n.º 2 (vigor 2006-09-01) is the president's requisition, with
the same text as LO 1/2006 art. 101 n.º 2. Also Lei 14/1979 [decreto] art. 163 (vigor 1900-01-01), citing
art. 94 n.º 2 (the requisition). -/
def acores155 (c : ForceCase) (presenceNeeded unjustifiedAbsence : Bool) : Option Pen :=
  art160Requisition c presenceNeeded unjustifiedAbsence

/-! ## Arts. 161, 163, 164 — fine-only offences -/

/-- Fine frame in euros (min, max). -/
abbrev Fine := Nat × Nat

/-- Source: LO 1/2006 [decreto] art. 161 (vigor 1900-01-01). Appointed to the polling board, does not take
up or abandons the functions "sem motivo aparente de força maior ou justa causa": fine 100 € – 2 000 €. -/
def art161 (appointed refusesOrAbandons forceMajeureOrJustCause : Bool) : Option Fine :=
  if appointed && refusesOrAbandons && !forceMajeureOrJustCause then some (100, 2000) else none

/-- Source: LO 1/2006 [decreto] art. 163 (vigor 1900-01-01). Bad-faith reclamação / recurso / protesto /
contra protesto, or an appeal "manifestamente infundado" against electoral bodies: fine 50 € – 1 000 €. -/
def art163 (badFaithFiling manifestlyUnfoundedAppeal : Bool) : Option Fine :=
  if badFaithFiling || manifestlyUnfoundedAppeal then some (50, 1000) else none

/-- Source: LO 1/2006 [decreto] art. 164 (vigor 1900-01-01). Failure to comply with, or unjustified delay
in, obligations imposed by the law, "na falta de incriminação prevista nos artigos anteriores": fine
100 € – 1 000 €. -/
def art164 (breachOfLegalDuty coveredByEarlierArticle : Bool) : Option Fine :=
  if breachOfLegalDuty && !coveredByEarlierArticle then some (100, 1000) else none

def fineOnly (f : Fine) : Pen := ⟨0, 0, f.1, f.2⟩

/-- The commander's liability under arts. 160 / 164 combined, with art. 160 read literally. -/
def commanderLiteral (c : ForceCase) (needed absent dutyBreach : Bool) : Option Pen :=
  match art160Literal c needed absent with
  | some p => some p
  | none => (art164 dutyBreach false).map fineOnly

/-- With the number as printed in art. 160, a commander who unjustifiably ignores a requisition
(art. 101 n.º 2) gets at most the residual fine of art. 164 (≤ 1 000 €). Only the wrong reference
(n.º 3 for n.º 2) is a finding; that he goes without prison is not claimed. -/
theorem art160_literal_requisition_leaves_only_art164 (d : Bool) :
    art160Literal .requisition true true = none ∧
    ∀ p, commanderLiteral .requisition true true d = some p → p.hi = 0 ∧ p.fHi ≤ 1000 := by
  refine ⟨rfl, ?_⟩
  intro p hp
  cases d <;> simp [commanderLiteral, art160Literal, art101Number, art164, fineOnly] at hp <;>
    subst hp <;> decide

/-- Finding: the Açores law, which cites the paragraph of the requisition, and the corrected reading
punish that case with prison up to 1 year; the number as printed in art. 160 only covers the
commander's own initiative, where there is no requisition to answer. -/
theorem acores_requisition_prison :
    acores155 .requisition true true = some upToOneYear ∧ upToOneYear.hi = 12 ∧
    art160Literal .ownInitiative true true = some upToOneYear ∧
    acores155 .ownInitiative true true = none := by decide

/-- The two readings never apply to the same case. -/
theorem art160_readings_disjoint (c : ForceCase) (n a : Bool) :
    art160Literal c n a = none ∨ art160Requisition c n a = none := by
  cases c <;> simp [art160Literal, art160Requisition, art101Number]

/-- The residual art. 164 never applies when an earlier article covers the conduct. -/
theorem art164_residual (b : Bool) : art164 b true = none := by cases b <;> rfl

/-- Every frame in this batch is well-formed and stays within 2 years of prison. -/
theorem frames_wellformed :
    [fraudFrame, ⟨6, 24, 0, 0⟩, ⟨12, 24, 0, 0⟩, ⟨cpPrison.lo, 12, 100, 500⟩, upToOneYear,
      fineOnly (100, 2000), fineOnly (50, 1000), fineOnly (100, 1000)].all
      (fun p => decide (p.lo ≤ p.hi ∧ p.fLo ≤ p.fHi ∧ p.hi ≤ 24)) = true := by decide

/-! ## Art. 165 — certificates -/

inductive CertKind
  | candidacy      -- a) "necessárias para instrução do processo de apresentação de candidaturas"
  | generalCount   -- b) "certidões de apuramento geral"
  deriving DecidableEq, Repr

/-- Source: LO 1/2006 [decreto] art. 165 (vigor 1900-01-01). Certificates a) and b) are mandatorily issued,
at the request of any interested party, "no prazo de três dias". `req`, `issue`: day numbers. -/
def certOnTime (_k : CertKind) (req issue : Nat) : Prop := req ≤ issue ∧ issue ≤ req + 3

/-- Source: LO 1/2006 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Candidacies "até 40 dias antes da data
marcada para as eleições": last filing day for election day `E`. -/
def lastFilingDay (E : Nat) : Nat := E - 40

/-- A candidacy certificate issued at the latest admissible moment still arrives by the filing day iff it
was requested by day E − 43. -/
theorem cert_safe_iff (E req : Nat) (hE : 43 ≤ E) :
    req + 3 ≤ lastFilingDay E ↔ req ≤ E - 43 := by
  unfold lastFilingDay; omega

/-! ## Art. 167 — end of deadlines -/

/-- Source: LO 1/2006 [decreto] art. 167 n.º 2 (vigor 1900-01-01). Court registries for art. 25: "Das 9
horas e 30 minutos às 12 horas e 30 minutos; Das 14 às 18 horas" (minutes since midnight). -/
def registryHours : List (Nat × Nat) := [(9 * 60 + 30, 12 * 60 + 30), (14 * 60, 18 * 60)]

def isOpen (m : Nat) : Bool := registryHours.any (fun s => decide (s.1 ≤ m ∧ m < s.2))

def closingTime : Nat := 18 * 60

/-- Source: LO 1/2006 [decreto] art. 167 n.º 1 (vigor 1900-01-01). When the act involves public entities
or services, the deadline ends at the end of their normal hours on the last day; otherwise (general rule)
at the end of that day. Result: instant in minutes. -/
def termInstant (publicService : Bool) (lastDay endOfHours : Nat) : Nat :=
  if publicService then lastDay * 1440 + endOfHours else (lastDay + 1) * 1440

/-- Source: LO 1/2006 [decreto] art. 167 n.ºs 1–2 and art. 25 n.º 2 (vigor 1900-01-01). A candidacy
submitted at instant `t` is timely iff before 18:00 of day E − 40. -/
def art25Timely (E t : Nat) : Prop := t < termInstant true (lastFilingDay E) closingTime

theorem art25_timely_iff (E d m : Nat) (hm : m < 1440) :
    art25Timely E (d * 1440 + m) ↔ d < E - 40 ∨ (d = E - 40 ∧ m < 18 * 60) := by
  unfold art25Timely termInstant lastFilingDay closingTime
  simp only [if_true]
  omega

/-- The registries are open 7 hours per day and closed over the 12:30–14:00 lunch break. -/
theorem registry_hours :
    (registryHours.map (fun s => s.2 - s.1)).foldl (· + ·) 0 = 420 ∧
    (List.range 90).all (fun k => !isOpen (12 * 60 + 30 + k)) = true ∧
    isOpen (18 * 60) = false := by decide

end Law.Acts.LO_1_2006.P028
