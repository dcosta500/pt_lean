import Law.Common
import Law.Penal.Frames
import Law.Prazos.Counting

/-!
# Lei 34/2009 (data processing in the judicial system) — batch 007

All text read from `data/dre.sqlite3` (`Lei 34/2009 [corpo]`).

## Articles formalized
* art. 21 — categories of data that may be collected about an *arguido*: which categories are
  conditional on the person being natural / legal, on the coercive measure applied, or on the
  kind of final decision (`collectable`).
* art. 25 n.ºs 1, 3, 4, 7 — composition of the Comissão para a Coordenação da Gestão dos Dados
  (seat counts, using art. 24 n.ºs 1–5 to count the designating entities), 4-year mandate,
  report at the end of every 2-year period.
* art. 42 n.ºs 2–3 — access-permission register to be erased 10 years after each entry.
* arts. 47–52 — criminal frames (prison and fine), including the aggravations "para o dobro dos
  seus limites" (50 n.º 2, 51 n.º 2), "de metade dos seus limites" (52 n.º 2) and negligence
  (51 n.º 3, 52 n.º 3).
* art. 59 — technical adaptations within two years of entry into force.
* art. 61 — entry into force six months after publication (Diário da República n.º 134/2009,
  Série I de 2009-07-14, as given in the DB header).

## Modelling choices
* Durations in days with the convention of `Law.Penal.Frames` (month = 30, year = 360). The
  general minima (1 month prison, 10 fine days) come from CP arts. 41 n.º 1 / 47 n.º 1 as
  encoded in `Law.Penal.Frames` (`prisonMin`, `fineMin`); "agravada ... dos seus limites" is
  read as scaling both minimum and maximum.
* Dates in months/years are counted with `Law.Prazos.addMonths` (CC 279 c)).
* Art. 51 n.º 2 "particularmente grave" and art. 52 n.º 1 "justa causa" are judgment inputs.
* Art. 52 n.º 3 (negligence) is read as an autonomous frame: the n.º 2 aggravations are not
  applied to it. Art. 51 n.º 3 "em ambos os casos" means the negligent frame is the same whether
  or not the damage is particularly serious.

## Notes (not findings)
* Art. 51 n.º 2 doubles the fine to 480 days, above the CP art. 47 n.º 1 maximum of 360 days,
  which holds only "em regra" (`art51_grave_fine_exceeds_cp47`).
* Art. 52 n.º 3 sets negligent prison at 6 months but keeps the fine at 120 days, the same fine as
  art. 51 n.º 3 whose prison is 1 year (`neg52_vs_neg51`): an uneven but lawful choice.
* Art. 21: the DB text labels the last item "eee)" right after "dd)"; read as "ee)" (DB/drafting
  artefact, no effect).
* Art. 61 opens with "Sem prejuízo do disposto no artigo anterior"; art. 60 is outside this batch
  and is not modelled.

## Left out
* Art. 25 n.ºs 2, 5, 6 (powers, access rights, internal regulation) and art. 42 n.ºs 1, 4 (list of
  security controls, periodic back-ups): organisational, no decidable condition.
-/

namespace Law.Acts.Lei_34_2009.P007

open Law Law.Penal.Frames

/-! ## Art. 21 — data about the arguido -/

/-- The categories a)–ee) of art. 21. -/
inductive Category
  | nome | alcunhas | idCivil | nif | domicilios | telefone | telemovel | telecopia | email | nib
  | profissao | naturezaJuridica | tiposCrime | relacaoVitima | antecedentes | detencao
  | medidasCoacao | localMedidaPrivativa | tribunalPreso | contumacia | decisaoInquerito
  | decisaoFinal | transito | cumulo | diasMulta | duracaoPrisao | extincao | defensor
  deriving DecidableEq, Repr

/-- Coercive measure that determines whether item s) applies. -/
inductive Measure | prisaoPreventiva | permanenciaHabitacao | other
  deriving DecidableEq, Repr

/-- The facts of the arguido on which art. 21 makes a category conditional. -/
structure Arguido where
  singular : Bool                 -- pessoa singular (else colectiva)
  measures : List Measure         -- medidas de coacção aplicadas
  condenatoria : Bool             -- decisão final condenatória
  condMulta : Bool                -- condenação em multa
  condPrisao : Bool               -- condenação em prisão

/-- Source: Lei 34/2009 [corpo] art. 21 (vigor 1900-01-01). Whether a category may be collected
about the arguido: c), l), o) only for natural persons; m) only for legal persons; s) only if
prisão preventiva or obrigação de permanência na habitação was applied; aa) only for a
condemnatory decision; bb) only for a conviction to a fine; cc) only for a conviction to prison. -/
def collectable (a : Arguido) : Category → Bool
  | .idCivil | .profissao | .relacaoVitima => a.singular
  | .naturezaJuridica => !a.singular
  | .localMedidaPrivativa =>
      a.measures.contains .prisaoPreventiva || a.measures.contains .permanenciaHabitacao
  | .cumulo => a.condenatoria
  | .diasMulta => a.condenatoria && a.condMulta
  | .duracaoPrisao => a.condenatoria && a.condPrisao
  | _ => true

/-- Natural and legal persons never share the person-type-specific categories. -/
theorem person_type_exclusive (a : Arguido) :
    ¬ (collectable a .profissao = true ∧ collectable a .naturezaJuridica = true) := by
  cases h : a.singular <;> simp [collectable, h]

/-- Without a conviction none of aa)–cc) may be recorded. -/
theorem no_conviction_no_sentence_data (a : Arguido) (h : a.condenatoria = false) :
    collectable a .cumulo = false ∧ collectable a .diasMulta = false ∧
      collectable a .duracaoPrisao = false := by
  simp [collectable, h]

/-! ## Art. 25 — the coordination commission -/

/-- Source: Lei 34/2009 [corpo] art. 24 n.ºs 1–5 (vigor 1900-01-01). Entities of n.ºs 1–3 (CSM,
CSTAF, PGR) and of n.ºs 4–5 (Conselho de Acompanhamento dos Julgados de Paz, GRAL). -/
def entities1to3 : Nat := 3
def entities4to5 : Nat := 2

/-- Source: Lei 34/2009 [corpo] art. 25 n.º 1 a), b) and n.º 3 a)–d) (vigor 1900-01-01). Seats:
2 per entity of art. 24 n.ºs 1–3, 1 per entity of n.ºs 4–5, plus president, 2 AR, 2 ITIJ, 2 DGAJ. -/
def seats : Nat := 2 * entities1to3 + 1 * entities4to5 + (1 + 2 + 2 + 2)

/-- Source: Lei 34/2009 [corpo] art. 25 n.º 1 a), b), n.º 3 c), d) (vigor 1900-01-01). Seats that
must be held by someone with technical competence in systems administration (at least). -/
def technicalSeats : Nat := 1 * entities1to3 + 1 * entities4to5 + 1 + 1

/-- Source: Lei 34/2009 [corpo] art. 25 n.º 3 a), b), n.º 4 (vigor 1900-01-01). Seats designated by
the Assembleia da República (the president and two representatives). -/
def arSeats : Nat := 1 + 2

/-- The commission has 15 members, an odd number; at least 7 are technical; the AR designates 3. -/
theorem composition : seats = 15 ∧ seats % 2 = 1 ∧ technicalSeats = 7 ∧ arSeats = 3 := by decide

/-- Source: Lei 34/2009 [corpo] art. 25 n.º 1 (vigor 1900-01-01). End of a mandate of four years. -/
def mandateEnd (start : Date) : Date := Law.Prazos.addMonths start 48

/-- Source: Lei 34/2009 [corpo] art. 25 n.º 7 (vigor 1900-01-01). End of the k-th two-year period,
at which a report is due (to the AR and every designating entity). -/
def reportDue (start : Date) (k : Nat) : Date := Law.Prazos.addMonths start (24 * k)

/-- The second report falls exactly at the end of the mandate. -/
theorem second_report_at_mandate_end (start : Date) : reportDue start 2 = mandateEnd start := rfl

/-! ## Art. 42 n.º 3 — access-permission register -/

/-- Source: Lei 34/2009 [corpo] art. 42 n.º 3 (vigor 1900-01-01). Date on which a permission entry
must be erased: 10 years after it was registered. -/
def permissionEraseDate (registered : Date) : Date := Law.Prazos.addMonths registered 120

/-- Source: Lei 34/2009 [corpo] art. 42 n.ºs 2–3 (vigor 1900-01-01). The entry must already have been
erased on `today`. -/
def mustBeErased (registered today : Date) : Bool := decide (permissionEraseDate registered ≤ today)

/-- A permission registered on 29 Feb 2024 is erased on 28 Feb 2034 (CC 279 c)). -/
example : permissionEraseDate ⟨2024, 2, 29⟩ = ⟨2034, 2, 28⟩ := by decide

/-! ## Arts. 47–52 — crimes -/

/-- A criminal frame in days: prison [pLo, pHi] alternative to fine [fLo, fHi] days. -/
structure Frame where
  pLo : Nat
  pHi : Nat
  fLo : Nat
  fHi : Nat
  deriving DecidableEq, Repr

/-- "prisão até `p` ou multa até `f` dias", with the CP general minima. -/
def upTo (p f : Nat) : Frame := ⟨prisonMin, p, fineMin, f⟩

def Frame.double (x : Frame) : Frame := ⟨2 * x.pLo, 2 * x.pHi, 2 * x.fLo, 2 * x.fHi⟩
/-- Raise by half of the limits (exact on every frame used here, all limits being even). -/
def Frame.half (x : Frame) : Frame :=
  ⟨x.pLo + x.pLo / 2, x.pHi + x.pHi / 2, x.fLo + x.fLo / 2, x.fHi + x.fHi / 2⟩
/-- Componentwise "no milder than". -/
def Frame.le (x y : Frame) : Bool := x.pLo ≤ y.pLo && x.pHi ≤ y.pHi && x.fLo ≤ y.fLo && x.fHi ≤ y.fHi

/-- Source: Lei 34/2009 [corpo] art. 47 (vigor 1900-01-01). Desvio de dados (intentional): prisão
até 2 anos ou multa até 240 dias. -/
def art47 : Frame := upTo (2 * year) 240
/-- Source: Lei 34/2009 [corpo] art. 48 (vigor 1900-01-01). Intentional use incompatible with the
purpose of collection: prisão até 2 anos ou multa até 240 dias. -/
def art48 : Frame := upTo (2 * year) 240
/-- Source: Lei 34/2009 [corpo] art. 49 (vigor 1900-01-01). Intentional illegal interconnection:
prisão até 2 anos ou multa até 240 dias. -/
def art49 : Frame := upTo (2 * year) 240

/-- Circumstances of art. 50 n.º 2 a)–c). -/
structure Acesso where
  violatesSecurityRules : Bool    -- a)
  enabledKnowledge : Bool         -- b)
  gaveAdvantage : Bool            -- c)

/-- Source: Lei 34/2009 [corpo] art. 50 n.ºs 1–2 (vigor 1900-01-01). Unauthorised access: prisão até
1 ano ou multa até 120 dias, doubled in both limits if any of n.º 2 a)–c) holds. -/
def art50 (c : Acesso) : Frame :=
  let base := upTo (1 * year) 120
  if c.violatesSecurityRules || c.enabledKnowledge || c.gaveAdvantage then base.double else base

/-- Source: Lei 34/2009 [corpo] art. 51 n.ºs 1–3 (vigor 1900-01-01). Erasure/destruction/alteration:
prisão até 2 anos ou multa até 240 dias; doubled if the damage is "particularmente grave";
negligence, "em ambos os casos", prisão até 1 ano ou multa até 120 dias. -/
def art51 (grave negligent : Bool) : Frame :=
  if negligent then upTo (1 * year) 120
  else if grave then (upTo (2 * year) 240).double else upTo (2 * year) 240

/-- Circumstances of art. 52 n.º 2 a)–c). -/
structure Sigilo where
  officialOrLawyer : Bool         -- a) funcionário, advogado, solicitador
  gainIntent : Bool               -- b)
  endangersReputation : Bool      -- c)

/-- Source: Lei 34/2009 [corpo] art. 52 n.ºs 1–3 (vigor 1900-01-01). Breach of professional secrecy
without justa causa nor consent: prisão até 2 anos ou multa até 240 dias; raised by half of the
limits if any of n.º 2 a)–c); negligence: prisão até 6 meses ou multa até 120 dias. Returns `none`
when there is justa causa or consent (no crime). -/
def art52 (justaCausaOuConsentimento negligent : Bool) (c : Sigilo) : Option Frame :=
  if justaCausaOuConsentimento then none
  else if negligent then some (upTo (6 * month) 120)
  else if c.officialOrLawyer || c.gainIntent || c.endangersReputation
    then some (upTo (2 * year) 240).half else some (upTo (2 * year) 240)

/-- Aggravated unauthorised access (art. 50 n.º 2) reaches the maxima of arts. 47–49 (2 years /
240 days), but with doubled minima (2 months / 20 days) against the CP minima there. -/
theorem art50_aggravated_vs_art47 :
    (art50 ⟨true, false, false⟩).pHi = art47.pHi ∧ (art50 ⟨true, false, false⟩).fHi = art47.fHi ∧
    art47.pLo < (art50 ⟨true, false, false⟩).pLo ∧ art47.fLo < (art50 ⟨true, false, false⟩).fLo ∧
    art47 = art48 ∧ art48 = art49 := by decide

/-- Negligent destruction (art. 51 n.º 3) equals simple unauthorised access (art. 50 n.º 1). -/
theorem art51_negligent_eq_art50_basic (g : Bool) : art51 g true = art50 ⟨false, false, false⟩ := by
  cases g <;> decide

/-- Art. 51 n.º 2: 4 years / 480 fine days, above the CP art. 47 "em regra" maximum of 360 days. -/
theorem art51_grave_fine_exceeds_cp47 :
    art51 true false = ⟨60, 4 * year, 20, 480⟩ ∧ fineMax < (art51 true false).fHi := by decide

/-- Art. 52 n.º 2: 45 days – 3 years / 15 – 360 fine days, the fine maximum exactly the CP one. -/
theorem art52_aggravated_frame :
    art52 false false ⟨true, false, false⟩ = some ⟨45, 3 * year, 15, 360⟩ ∧
      (upTo (2 * year) 240).half.fHi = fineMax := by decide

/-- Negligent breach of secrecy: half the prison of negligent destruction, same fine maximum. -/
theorem neg52_vs_neg51 (g : Bool) (c : Sigilo) :
    ∃ f, art52 false true c = some f ∧ 2 * f.pHi = (art51 g true).pHi ∧ f.fHi = (art51 g true).fHi := by
  cases g <;> exact ⟨_, rfl, by decide, by decide⟩

/-- Aggravations never soften, and negligence never exceeds the intentional frame (arts. 50–52). -/
theorem aggravation_and_negligence_monotone (g : Bool) (c : Sigilo) (a : Acesso) :
    (art50 ⟨false, false, false⟩).le (art50 a) = true ∧
    (art51 g true).le (art51 false false) = true ∧ (art51 false false).le (art51 true false) = true ∧
    (∀ f, art52 false false c = some f → (upTo (2 * year) 240).le f = true) ∧
    (∀ f, art52 false true c = some f → ∀ h, art52 false false c = some h → f.le h = true) := by
  obtain ⟨a1, a2, a3⟩ := a
  obtain ⟨c1, c2, c3⟩ := c
  cases g <;> cases a1 <;> cases a2 <;> cases a3 <;> cases c1 <;> cases c2 <;> cases c3 <;>
    refine ⟨by decide, by decide, by decide, ?_, ?_⟩ <;>
    first
    | (intro f hf; simp only [art52] at hf; cases hf; decide)
    | (intro f hf h hh; simp only [art52] at hf hh; cases hf; cases hh; decide)

/-! ## Arts. 59 and 61 — dates -/

/-- Source: Lei 34/2009 [corpo] art. 61 (vigor 1900-01-01). Entry into force: six months after
publication (published 2009-07-14). -/
def publication : Date := ⟨2009, 7, 14⟩
def entryIntoForce : Date := Law.Prazos.addMonths publication 6

/-- Source: Lei 34/2009 [corpo] art. 59 (vigor 1900-01-01). Last day for the technical adaptations:
two years after entry into force. -/
def adaptationDeadline : Date := Law.Prazos.addMonths entryIntoForce 24

/-- Source: Lei 34/2009 [corpo] art. 59 (vigor 1900-01-01). An adaptation made on `d` is timely. -/
def adaptationTimely (d : Date) : Bool := decide (d ≤ adaptationDeadline)

theorem dates : entryIntoForce = ⟨2010, 1, 14⟩ ∧ adaptationDeadline = ⟨2012, 1, 14⟩ := by decide

end Law.Acts.Lei_34_2009.P007
