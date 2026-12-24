import Law.Common

/-!
# DLR 23/1999/M (Madeira regional public-service careers), batch 007: recruitment to auxiliary and worker careers

## Articles formalized (text from `data/dre.sqlite3`, ctx `decreto`)
* art. 5 (encarregado de centro de trabalho protegido), art. 7 (chefe de armazém do IVM), art. 8 (mestre marítimo),
  art. 9 (marinheiro), art. 12 (encarregado de instalações e equipamentos), art. 14 (operário especializado),
  art. 15 (empregado agrícola), art. 16 (operário indiferenciado), art. 18 (encarregado de arquivo e economato),
  art. 20 (operador de som e imagem, operador de fotografia e artesão).

## Modelling choices and readings
* Classified ladders (arts. 7, 14, 15, 16) share one type `Grade` (principal, 1.ª, 2.ª, 3.ª) and a `feeder` map
  ("respectivamente"): a grade is filled from the grade immediately below; the bottom grade of each ladder is the
  entry grade, filled from holders of the escolaridade obrigatória. Art. 15 has no 3.ª classe: its entry grade is
  the 2.ª classe.
* "Com o mínimo de três anos classificados de Bom" (arts. 5, 7, 14) and "três anos de bom e efectivo serviço"
  (arts. 8, 9, 15, 16) are both encoded as a count of years in the feeder category with a service classification of
  at least Bom (`yearsAtLeastBom`). "Classificados de Bom" is read as "not below Bom", the wording art. 20 n.º 2 uses
  expressly; `exactBom_reading_differs` shows the strict reading would exclude a Muito Bom candidate.
* Selection method ("concurso", "provas práticas", "prestação de provas") is returned as a `Method`; arts. 5 and
  8 n.º 2 name none (`Method.unspecified`).
* Holding the required maritime licences (cartas) and "experiência profissional adequada" (arts.
  12, 18) are `Bool` inputs. The carta de marinheiro de 2.ª classe is required «nos termos do
  artigo 69.º do Regulamento de Inscrição Marítima, Matrícula e Lotação dos Navios da Marinha
  Mercante e da Pesca (RIM)»; the RIM itself is not restated.
* Arts. 12 n.º 2 and 18 n.º 2 ("progressão faz-se em módulos de três anos"): one escalão per full 3-year module,
  starting at escalão 1, capped at a parameter `topEscalao` (the number of escalões is not in this batch's text).

## Theorems
* `chefeArmazem_minYears_principal`, `operarioEspecializado_minYears_principal`: at least 9 years of Bom service
  from the entry grade to principal.
* `empregadoAgricola_minYears_principal`: 6 years (one step fewer, the ladder has no 3.ª classe).
* `seaStep_matches_rules`: the per-step years table agrees with arts. 8-9 (exact threshold, one year short fails).
* `mestre1_minYears_from_marinheiro2`: at least 14 years of good service from marinheiro de 2.ª classe to mestre
  marítimo de 1.ª classe (4 + 4 + 3 + 3).
* `progression_monotone`, `progression_step`: escalão never falls with time and rises exactly at module boundaries.
* `arquivo_requires_higher_escalao`: art. 18 requires a strictly higher feeder escalão (6.º) than art. 12 (2.º).

## Findings
None.

## Notes
* Art. 7 n.º 1 reads "chefe de armazém de 1.ª classe de 2.ª classe e de 3.ª classe" (missing comma); the
  "respectivamente" pairing is unambiguous. Note, not a finding.
* Art. 16 n.º 1 says "para a categoria de operário indiferenciado principal, de 1.ª classe e de 2.ª classe"
  (singular "categoria" for three grades); harmless.
* Art. 20 n.º 2 counts six years "na categoria" without naming the intermediate categories of those careers; the
  candidate's years in their current category of the same career are an input.

## Left out
Content of the tests and of the concurso procedure (not in the text).
-/

namespace Law.Acts.DLR_23_1999_M.P007

open Law

/-- Service classification, ordered. -/
inductive Classif where
  | deficiente | naoSatisfatorio | regular | bom | muitoBom
  deriving DecidableEq, Repr

def Classif.rank : Classif → Nat
  | .deficiente => 0 | .naoSatisfatorio => 1 | .regular => 2 | .bom => 3 | .muitoBom => 4

/-- "Classificação não inferior a Bom". -/
def Classif.atLeastBom (c : Classif) : Bool := decide (c.rank ≥ Classif.bom.rank)

/-- Selection method named by the article. -/
inductive Method where
  | concurso | provasPraticas | provas | concursoProvasPraticas | unspecified
  deriving DecidableEq, Repr

/-- Grades of a classified ladder. -/
inductive Grade where
  | principal | primeira | segunda | terceira
  deriving DecidableEq, Repr

/-- The grade immediately below ("respectivamente"); `none` for the bottom of a four-grade ladder. -/
def feeder : Grade → Option Grade
  | .principal => some .primeira
  | .primeira => some .segunda
  | .segunda => some .terceira
  | .terceira => none

/-- An applicant to a ladder grade: current grade in the same career (if any), years in that grade with a
classification of at least Bom (or "bom e efectivo serviço"), and the escolaridade obrigatória. -/
structure LadderApplicant where
  current : Option Grade
  yearsAtLeastBom : Nat
  escolaridade : Bool
  deriving Repr

/-- Generic rule of a ladder whose entry grade is `entry` and whose promotions need `years` years in the feeder. -/
def ladderEligible (entry : Grade) (years : Nat) (target : Grade) (a : LadderApplicant) : Bool :=
  if target = entry then a.escolaridade
  else match feeder target with
    | some f => a.current == some f && decide (a.yearsAtLeastBom ≥ years)
    | none => false

/-- Minimum years of qualifying service from the entry grade to `target` (each promotion costs `years`). -/
def ladderMinYears (entry : Grade) (years : Nat) : Grade → Nat
  | .terceira => 0
  | .segunda => if entry = .segunda then 0 else years
  | .primeira => if entry = .primeira then 0 else
      years + (if entry = .segunda then 0 else years)
  | .principal => years + (if entry = .primeira then 0 else
      years + (if entry = .segunda then 0 else years))

/-! ### Art. 5 -/

/-- Source: DLR 23/1999/M [decreto] art. 5 (vigor 1900-01-01). Encarregado de centro de trabalho protegido: filled
from auxiliares de centro de trabalho protegido with at least three years in the category classified Bom; no
selection method named. -/
def encarregadoCTPEligible (isAuxiliarCTP : Bool) (yearsAtLeastBom : Nat) : Bool :=
  isAuxiliarCTP && decide (yearsAtLeastBom ≥ 3)

/-- Source: DLR 23/1999/M [decreto] art. 5 (vigor 1900-01-01). No selection method is named. -/
def encarregadoCTPMethod : Method := .unspecified

/-! ### Arts. 7, 14, 15, 16 -/

/-- Source: DLR 23/1999/M [decreto] art. 7 n.º 1 (vigor 1900-01-01). Chefe de armazém principal/1.ª/2.ª from
1.ª/2.ª/3.ª with three years classified Bom; n.º 2: 3.ª classe from the escolaridade obrigatória. -/
def chefeArmazemEligible (target : Grade) (a : LadderApplicant) : Bool :=
  ladderEligible .terceira 3 target a

/-- Source: DLR 23/1999/M [decreto] art. 7 n.º 2 (vigor 1900-01-01). Every grade is filled by concurso. -/
def chefeArmazemMethod (_ : Grade) : Method := .concurso

/-- Source: DLR 23/1999/M [decreto] art. 14 n.º 1 (vigor 1900-01-01). Operário especializado principal/1.ª/2.ª from
1.ª/2.ª/3.ª with three years classified Bom; n.º 2: 3.ª classe from the escolaridade obrigatória. -/
def operarioEspecializadoEligible (target : Grade) (a : LadderApplicant) : Bool :=
  ladderEligible .terceira 3 target a

/-- Source: DLR 23/1999/M [decreto] art. 14 n.º 2 (vigor 1900-01-01). Every grade is filled by concurso. -/
def operarioEspecializadoMethod (_ : Grade) : Method := .concurso

/-- Source: DLR 23/1999/M [decreto] art. 15 n.º 1 (vigor 1900-01-01). Empregado agrícola principal/1.ª from 1.ª/2.ª
with three years of good and effective service; n.º 2: 2.ª classe (entry) from the escolaridade obrigatória; the
ladder has no 3.ª classe. -/
def empregadoAgricolaEligible (target : Grade) (a : LadderApplicant) : Bool :=
  target ≠ .terceira && ladderEligible .segunda 3 target a

/-- Source: DLR 23/1999/M [decreto] art. 15 n.º 2 (vigor 1900-01-01). Provas práticas for promotion, provas for entry. -/
def empregadoAgricolaMethod : Grade → Method
  | .segunda => .provas
  | _ => .provasPraticas

/-- Source: DLR 23/1999/M [decreto] art. 16 n.º 1 (vigor 1900-01-01). Operário indiferenciado principal/1.ª/2.ª from
1.ª/2.ª/3.ª with three years of good and effective service; n.º 2: 3.ª classe from the escolaridade obrigatória. -/
def operarioIndiferenciadoEligible (target : Grade) (a : LadderApplicant) : Bool :=
  ladderEligible .terceira 3 target a

/-- Source: DLR 23/1999/M [decreto] art. 16 n.º 2 (vigor 1900-01-01). Provas práticas for promotion, provas for entry. -/
def operarioIndiferenciadoMethod : Grade → Method
  | .terceira => .provas
  | _ => .provasPraticas

theorem chefeArmazem_minYears_principal : ladderMinYears .terceira 3 .principal = 9 := by decide
theorem operarioEspecializado_minYears_principal : ladderMinYears .terceira 3 .principal = 9 := by decide
theorem empregadoAgricola_minYears_principal : ladderMinYears .segunda 3 .principal = 6 := by decide

/-- Promotion never skips a grade: a holder of 3.ª classe can never be eligible for 1.ª classe or principal. -/
theorem chefeArmazem_no_skip (a : LadderApplicant) (h : a.current = some .terceira) :
    chefeArmazemEligible .primeira a = false ∧ chefeArmazemEligible .principal a = false := by
  simp [chefeArmazemEligible, ladderEligible, feeder, h]

/-- The "classificados de Bom" reading matters: with the strict reading ("exactly Bom") a Muito Bom year would not
count; under the adopted reading it does. -/
theorem exactBom_reading_differs :
    Classif.muitoBom.atLeastBom = true ∧ (Classif.muitoBom == Classif.bom) = false := by decide

/-! ### Arts. 8, 9: maritime ladder -/

/-- Maritime categories. -/
inductive Sea where
  | marinheiro2 | marinheiro1 | mestre3 | mestre2 | mestre1
  deriving DecidableEq, Repr

structure SeaApplicant where
  current : Option Sea
  yearsGoodService : Nat
  escolaridade : Bool
  cartaMarinheiro2 : Bool
  cartaMarinheiro1 : Bool
  cartaMestreTrafegoLocal : Bool
  deriving Repr

/-- Source: DLR 23/1999/M [decreto] art. 8 n.º 1 (vigor 1900-01-01). Mestre 1.ª/2.ª from mestre 2.ª/3.ª with three
years of good and effective service; n.º 2: mestre 3.ª from marinheiro 1.ª with four years and the carta de mestre
de tráfego local. -/
def mestreEligible (target : Sea) (a : SeaApplicant) : Bool :=
  match target with
  | .mestre1 => a.current == some .mestre2 && decide (a.yearsGoodService ≥ 3)
  | .mestre2 => a.current == some .mestre3 && decide (a.yearsGoodService ≥ 3)
  | .mestre3 => a.current == some .marinheiro1 && decide (a.yearsGoodService ≥ 4) && a.cartaMestreTrafegoLocal
  | _ => false

/-- Source: DLR 23/1999/M [decreto] art. 9 n.º 1 (vigor 1900-01-01). Marinheiro 1.ª from marinheiro 2.ª with four
years and the carta de marinheiro de 1.ª classe; n.º 2: marinheiro 2.ª from the escolaridade obrigatória with the
carta de marinheiro de 2.ª classe (RIM art. 69, an input). -/
def marinheiroEligible (target : Sea) (a : SeaApplicant) : Bool :=
  match target with
  | .marinheiro1 => a.current == some .marinheiro2 && decide (a.yearsGoodService ≥ 4) && a.cartaMarinheiro1
  | .marinheiro2 => a.escolaridade && a.cartaMarinheiro2
  | _ => false

/-- Source: DLR 23/1999/M [decreto] art. 8 n.º 2 (vigor 1900-01-01). Methods: provas práticas for mestre 1.ª/2.ª and
marinheiro 1.ª (art. 9 n.º 1), provas for marinheiro 2.ª (art. 9 n.º 2), none named for mestre 3.ª. -/
def seaMethod : Sea → Method
  | .mestre1 | .mestre2 | .marinheiro1 => .provasPraticas
  | .mestre3 => .unspecified
  | .marinheiro2 => .provas

/-- Years of good service required in the feeder category (arts. 8, 9) to reach each category. -/
def seaStepYears : Sea → Nat
  | .marinheiro2 => 0 | .marinheiro1 => 4 | .mestre3 => 4 | .mestre2 => 3 | .mestre1 => 3

/-- Feeder category of each maritime category. -/
def seaFeeder : Sea → Option Sea
  | .marinheiro2 => none | .marinheiro1 => some .marinheiro2 | .mestre3 => some .marinheiro1
  | .mestre2 => some .mestre3 | .mestre1 => some .mestre2

/-- Minimum years of good service from entry as marinheiro de 2.ª classe. -/
def seaMinYears : Sea → Nat
  | .marinheiro2 => 0
  | .marinheiro1 => seaStepYears .marinheiro1
  | .mestre3 => seaStepYears .mestre3 + seaStepYears .marinheiro1
  | .mestre2 => seaStepYears .mestre2 + seaStepYears .mestre3 + seaStepYears .marinheiro1
  | .mestre1 => seaStepYears .mestre1 + seaStepYears .mestre2 + seaStepYears .mestre3 + seaStepYears .marinheiro1

/-- The step table agrees with the eligibility rules: an applicant from the feeder with exactly the step years and
every licence is eligible, and with one year less is not. -/
theorem seaStep_matches_rules (t : Sea) (f : Sea) (hf : seaFeeder t = some f) :
    let ok : SeaApplicant := ⟨some f, seaStepYears t, true, true, true, true⟩
    let short : SeaApplicant := ⟨some f, seaStepYears t - 1, true, true, true, true⟩
    (mestreEligible t ok || marinheiroEligible t ok) = true ∧
    (mestreEligible t short || marinheiroEligible t short) = false := by
  cases t <;> simp [seaFeeder] at hf <;> subst hf <;> decide

theorem mestre1_minYears_from_marinheiro2 : seaMinYears .mestre1 = 14 := by decide

/-- The licence is decisive: without the carta de mestre de tráfego local no length of service qualifies. -/
theorem mestre3_needs_carta (a : SeaApplicant) (h : a.cartaMestreTrafegoLocal = false) :
    mestreEligible .mestre3 a = false := by
  simp [mestreEligible, h]

/-! ### Arts. 12, 18: encarregados with three-year progression modules -/

/-- Source: DLR 23/1999/M [decreto] art. 12 n.º 1 (vigor 1900-01-01). Encarregado de instalações e equipamentos, by
concurso, from pessoal auxiliar at the 2.º escalão or above with adequate professional experience. -/
def encarregadoInstalacoesEligible (isPessoalAuxiliar : Bool) (escalao : Nat) (experienciaAdequada : Bool) : Bool :=
  isPessoalAuxiliar && decide (escalao ≥ 2) && experienciaAdequada

/-- Source: DLR 23/1999/M [decreto] art. 18 n.º 1 (vigor 1900-01-01). Encarregado de arquivo e economato, by
concurso, from operadores de reprografia at the 6.º escalão or above with adequate professional experience. -/
def encarregadoArquivoEligible (isOperadorReprografia : Bool) (escalao : Nat) (experienciaAdequada : Bool) : Bool :=
  isOperadorReprografia && decide (escalao ≥ 6) && experienciaAdequada

/-- Source: DLR 23/1999/M [decreto] art. 12 n.º 2 (vigor 1900-01-01). Also art. 18 n.º 2: progression in modules of
three years; escalão after `years` full years in the category, from escalão 1, capped at `topEscalao`. -/
def progressionEscalao (topEscalao years : Nat) : Nat := min topEscalao (1 + years / 3)

/-- Source: DLR 23/1999/M [decreto] art. 18 n.º 2 (vigor 1900-01-01). Same three-year module as art. 12 n.º 2. -/
def arquivoProgressionEscalao (topEscalao years : Nat) : Nat := progressionEscalao topEscalao years

theorem progression_monotone (top y₁ y₂ : Nat) (h : y₁ ≤ y₂) :
    progressionEscalao top y₁ ≤ progressionEscalao top y₂ := by
  unfold progressionEscalao
  have : y₁ / 3 ≤ y₂ / 3 := Nat.div_le_div_right h
  omega

/-- Below the cap, each completed module raises the escalão by exactly one. -/
theorem progression_step (top y : Nat) (h : 2 + y / 3 ≤ top) :
    progressionEscalao top (y + 3) = progressionEscalao top y + 1 := by
  unfold progressionEscalao
  have : (y + 3) / 3 = y / 3 + 1 := by omega
  omega

theorem arquivo_requires_higher_escalao :
    encarregadoArquivoEligible true 5 true = false ∧ encarregadoInstalacoesEligible true 5 true = true := by decide

/-! ### Art. 20 -/

/-- Source: DLR 23/1999/M [decreto] art. 20 n.º 1 (vigor 1900-01-01). Entry to each career (operador de som e imagem,
operador de fotografia, artesão): concurso of practical tests, from the escolaridade obrigatória. -/
def art20EntryEligible (escolaridade : Bool) : Bool := escolaridade

/-- Source: DLR 23/1999/M [decreto] art. 20 n.º 1 (vigor 1900-01-01). Entry method. -/
def art20EntryMethod : Method := .concursoProvasPraticas

/-- Source: DLR 23/1999/M [decreto] art. 20 n.º 2 (vigor 1900-01-01). Access to principal, by concurso, from members
of the same career with at least six years in the category and a classification not below Bom. -/
def art20PrincipalEligible (inCareer : Bool) (yearsInCategory : Nat) (c : Classif) : Bool :=
  inCareer && decide (yearsInCategory ≥ 6) && c.atLeastBom

theorem art20_regular_excluded (n : Nat) : art20PrincipalEligible true n .regular = false := by
  simp [art20PrincipalEligible, Classif.atLeastBom, Classif.rank]

end Law.Acts.DLR_23_1999_M.P007
