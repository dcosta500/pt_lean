import Law.Common

/-!
# Decreto-Lei n.º 289/2003 (air operators, JAR-OPS) — batch 002

## Formalized
* Art. 104 n.ºs 1-3: the classification of each contra-ordenação (identified by the number of the article's paragraph
  and its alínea) as `muito grave`, `grave` or `leve`; n.º 4: the 60 % / 40 % split of the coimas between the State and
  INAC. (N.º 5, "(Revogado.)", has no content.)
* Art. 105: the accessory sanctions INAC may apply (suspension of the COA, suspension of the pilot's licence) with their
  maximum durations, by infraction, recidivism and the specific provision violated; n.º 9 (publicity is allowed).
* Art. 106: precautionary seizure of the COA / pilot's licence and its maximum period.
* Art. 108: entry into force 30 days after publication; art. 59 n.º 4 on 1 January 2005.

## Modelling choices and readings
* An infraction is `Infracao n al`: paragraph `n` of art. 104 and alínea label `al` (as printed: "a", ..., "aa", ...).
  The substantive provision whose violation makes up each alínea is not encoded (that belongs to other articles).
* Art. 104 n.º 3 prints the label "s)" twice (art. 85 and art. 87 n.º 2); both are `leve`, so classification by label
  is not ambiguous. The labels "k" is not used; n.º 2 ends with "xx)" and "zz)" after "vv)".
* Art. 105 gives accessory sanctions that INAC "pode" apply: they are possibilities, not obligations. The list
  returned by `sancoesPossiveis` is the set of sanctions available (maximum duration in months; "um ano" = 12).
  "Máximo de um ano" and "até seis meses" are both ceilings.
* Art. 105 n.º 5 and 6 mention "alíneas a), b) e f)" / "a), b), c), e) e f)" of art. 72 n.º 1 "ou o n.º 2": read as a
  disjunction (the violation of any of the listed alíneas, or of n.º 2, suffices). The violated provisions are inputs.
* Art. 105 n.º 6 starts "Sem prejuízo do número anterior": both n.º 5 and 6 may apply to the same infraction.
* Art. 105 n.º 7: any violation of art. 89 n.º 8 (flag), n.º 8: the alíneas of art. 65 n.º 1 violated (list).
* "Reincidência" is a `Bool` input (the notion comes from DL 10/2004, not from this article).
* Art. 104 n.º 4: the split is done on integer cents, the State's share rounded down and INAC receiving the remainder
  (the text gives no rounding rule).
* Art. 108 n.º 1: the 30 days are counted as `Date.addDays` from the publication date (DR 264/2003 Série I-A, 2003-11-14).

## Findings
None. (Theorems `refs_105_existem`, `refs_106_existem` check that every alínea cited by arts. 105 and 106 exists in
art. 104 and `leves_sem_sancao_acessoria` that minor infractions never carry accessory sanctions.)

## Left out
The content of each infraction (the duties of other articles), the coima frames (DL 10/2004), the procedure.
-/

namespace Law.Acts.DL_289_2003.P002

/-- Gravity classes of art. 104. -/
inductive Gravidade | muitoGrave | grave | leve
  deriving DecidableEq, Repr

/-- An infraction of art. 104: paragraph `n` (1, 2 or 3) and alínea label. -/
structure Infracao where
  n : Nat
  al : String
  deriving DecidableEq, Repr

/-- Source: DL 289/2003 [decreto] art. 104 n.º 1 (vigor 2004-08-24). Alíneas of n.º 1: contra-ordenações muito graves. -/
def alineasMuitoGraves : List String :=
  ["a","b","c","d","e","f","g","h","i","j","l","m","n","o","p","q","r","s","t","u","v","x","z",
   "aa","bb","cc","dd","ee","ff","gg","hh","ii","jj","ll","mm","nn","oo","pp","qq","rr","ss","tt","uu","vv"]

/-- Source: DL 289/2003 [decreto] art. 104 n.º 2 (vigor 2004-08-24). Alíneas of n.º 2: contra-ordenações graves. -/
def alineasGraves : List String :=
  ["a","b","c","d","e","f","g","h","i","j","l","m","n","o","p","q","r","s","t","u","v","x","z",
   "aa","bb","cc","dd","ee","ff","gg","hh","ii","jj","ll","mm","nn","oo","pp","qq","rr","ss","tt","uu","vv","xx","zz"]

/-- Source: DL 289/2003 [decreto] art. 104 n.º 3 (vigor 2004-08-24). Alíneas of n.º 3: contra-ordenações leves
(the label "s" appears twice in the text, for arts. 85 and 87 n.º 2; listed here twice). -/
def alineasLeves : List String :=
  ["a","b","c","d","e","f","g","h","i","j","l","m","n","o","p","q","r","s","t","s"]

/-- Source: DL 289/2003 [decreto] art. 104 n.º 1 a 3 (vigor 2004-08-24). Gravity of an infraction (none if the alínea
does not exist). -/
def gravidade (i : Infracao) : Option Gravidade :=
  if i.n = 1 ∧ i.al ∈ alineasMuitoGraves then some .muitoGrave
  else if i.n = 2 ∧ i.al ∈ alineasGraves then some .grave
  else if i.n = 3 ∧ i.al ∈ alineasLeves then some .leve
  else none

/-- Source: DL 289/2003 [decreto] art. 104 n.º 4 (vigor 2004-08-24). Coimas collected by INAC: 60 % to the State (rounded
down), the remainder (40 %) to INAC; returns (State, INAC). -/
def repartirCoimas (total : Law.Cents) : Law.Cents × Law.Cents :=
  let estado := total * 60 / 100
  (estado, total - estado)

/-- Kinds of accessory sanction / seizure. -/
inductive Medida | suspensaoCOA | suspensaoLicencaPiloto
  deriving DecidableEq, Repr

/-- A measure INAC may apply, with its maximum duration in months. -/
structure MedidaPossivel where
  medida : Medida
  maxMeses : Nat
  deriving DecidableEq, Repr

/-- Facts about the case that art. 105 conditions on. -/
structure Caso where
  infracao : Infracao
  reincidente : Bool
  /-- alíneas of art. 72 n.º 1 that were violated -/
  art72n1 : List String := []
  /-- whether art. 72 n.º 2 was violated -/
  art72n2 : Bool := false
  /-- whether art. 89 n.º 8 was violated -/
  art89n8 : Bool := false
  /-- alíneas of art. 65 n.º 1 that were violated -/
  art65n1 : List String := []

/-- Source: DL 289/2003 [decreto] art. 105 n.º 1 a 8 (vigor 2004-08-24). Accessory sanctions INAC may apply together with
the coima (n.º 1 COA 1 year; n.º 2 COA 1 year on recidivism of vv; n.º 3 pilot's licence 6/3 months; n.º 4 licence 6
months on recidivism; n.º 5 licence 6 months and n.º 6 COA 1 year for ff; n.º 7 licence 6 months for ll; n.º 8 licence 6
months for ii of n.º 2). -/
def sancoesPossiveis (c : Caso) : List MedidaPossivel :=
  let i := c.infracao
  let n1 := i.n = 1
  let n2 := i.n = 2
  (if n1 ∧ i.al ∈ ["n","u","v","jj"] then [⟨.suspensaoCOA, 12⟩] else []) ++
  (if n1 ∧ i.al = "vv" ∧ c.reincidente then [⟨.suspensaoCOA, 12⟩] else []) ++
  (if n1 ∧ i.al ∈ ["c","d","e","h","i","j","l","m","z","bb","ee","hh","qq","rr"]
    then [⟨.suspensaoLicencaPiloto, 6⟩] else []) ++
  (if n2 ∧ i.al ∈ ["g","h","gg"] then [⟨.suspensaoLicencaPiloto, 3⟩] else []) ++
  (if c.reincidente ∧ ((n1 ∧ i.al ∈ ["o","p","q","r","t"]) ∨ (n2 ∧ i.al = "c"))
    then [⟨.suspensaoLicencaPiloto, 6⟩] else []) ++
  (if n1 ∧ i.al = "ff" ∧ (c.art72n2 ∨ c.art72n1.any (fun a => a ∈ ["a","b","f"]))
    then [⟨.suspensaoLicencaPiloto, 6⟩] else []) ++
  (if n1 ∧ i.al = "ff" ∧ (c.art72n2 ∨ c.art72n1.any (fun a => a ∈ ["a","b","c","e","f"]))
    then [⟨.suspensaoCOA, 12⟩] else []) ++
  (if n1 ∧ i.al = "ll" ∧ c.art89n8 then [⟨.suspensaoLicencaPiloto, 6⟩] else []) ++
  (if n2 ∧ i.al = "ii" ∧ c.art65n1.any (fun a => a ∈ ["l","m","n","o","p","q"])
    then [⟨.suspensaoLicencaPiloto, 6⟩] else [])

/-- Source: DL 289/2003 [decreto] art. 105 n.º 9 (vigor 2004-08-24). Punishment may be made public (art. 13 DL 10/2004):
always permitted for an existing infraction, whatever its gravity. -/
def publicidadePermitida (i : Infracao) : Bool := (gravidade i).isSome

/-- Source: DL 289/2003 [decreto] art. 106 (vigor 1900-01-01). Precautionary seizure INAC may order: COA up to one year
(n.º 1 d, n; n.º 2 q), pilot's licence up to six months (n.º 1 c). -/
def apreensaoCautelar (i : Infracao) : List MedidaPossivel :=
  (if (i.n = 1 ∧ i.al ∈ ["d","n"]) ∨ (i.n = 2 ∧ i.al = "q") then [⟨.suspensaoCOA, 12⟩] else []) ++
  (if i.n = 1 ∧ i.al = "c" then [⟨.suspensaoLicencaPiloto, 6⟩] else [])

/-- Publication date of DL 289/2003 (DR 264/2003, Série I-A, 2003-11-14). -/
def dataPublicacao : Law.Date := ⟨2003, 11, 14⟩

/-- Source: DL 289/2003 [decreto] art. 108 n.º 1 (vigor 1900-01-01). Entry into force: 30 days after publication. -/
def entradaEmVigor (publicacao : Law.Date) : Law.Date := publicacao.addDays 30

/-- Source: DL 289/2003 [decreto] art. 108 n.º 2 (vigor 1900-01-01). Art. 59 n.º 4 applies only from 1 January 2005. -/
def art59n4EmVigor (d : Law.Date) : Bool := decide (⟨2005, 1, 1⟩ ≤ d)

/-! ## Theorems -/

/-- Every alínea cited by art. 105 exists in the cited paragraph of art. 104. -/
theorem refs_105_existem :
    (∀ a ∈ ["n","u","v","jj","vv","c","d","e","h","i","j","l","m","z","bb","ee","hh","qq","rr",
            "o","p","q","r","t","ff","ll"], a ∈ alineasMuitoGraves) ∧
    (∀ a ∈ ["g","h","gg","c","ii"], a ∈ alineasGraves) := by decide

/-- Every alínea cited by art. 106 exists in art. 104. -/
theorem refs_106_existem :
    (∀ a ∈ ["d","n","c"], a ∈ alineasMuitoGraves) ∧ "q" ∈ alineasGraves := by decide

/-- Minor infractions (n.º 3) never carry accessory sanctions or seizure. -/
theorem leves_sem_sancao_acessoria (c : Caso) (h : c.infracao.n = 3) :
    sancoesPossiveis c = [] := by
  simp [sancoesPossiveis, h]

theorem leves_sem_apreensao (i : Infracao) (h : i.n = 3) : apreensaoCautelar i = [] := by
  simp [apreensaoCautelar, h]

/-- No accessory sanction exceeds one year of COA suspension or six months of licence suspension. -/
theorem sancoes_limitadas (c : Caso) :
    ∀ m ∈ sancoesPossiveis c,
      (m.medida = .suspensaoCOA → m.maxMeses = 12) ∧ (m.medida = .suspensaoLicencaPiloto → m.maxMeses ≤ 6) := by
  intro m hm
  simp only [sancoesPossiveis, List.mem_append, List.mem_ite_nil_right, List.mem_singleton] at hm
  rcases hm with ((((((((⟨_, h⟩ | ⟨_, h⟩) | ⟨_, h⟩) | ⟨_, h⟩) | ⟨_, h⟩) | ⟨_, h⟩) | ⟨_, h⟩) | ⟨_, h⟩) | ⟨_, h⟩) <;>
    subst h <;> simp

/-- Both n.º 5 and n.º 6 can apply together to the same infraction ff): licence and COA suspension. -/
theorem ff_cumula_licenca_e_coa :
    sancoesPossiveis { infracao := ⟨1, "ff"⟩, reincidente := false, art72n1 := ["a"] } =
      [⟨.suspensaoLicencaPiloto, 6⟩, ⟨.suspensaoCOA, 12⟩] := by decide

/-- An infraction ff) violating only art. 72 n.º 1 c) permits COA suspension but not licence suspension. -/
theorem ff_so_alinea_c :
    sancoesPossiveis { infracao := ⟨1, "ff"⟩, reincidente := false, art72n1 := ["c"] } =
      [⟨.suspensaoCOA, 12⟩] := by decide

/-- Recidivism matters for vv) and for o,p,q,r,t: without it there is no accessory sanction. -/
theorem sem_reincidencia_vv :
    sancoesPossiveis { infracao := ⟨1, "vv"⟩, reincidente := false } = [] ∧
    sancoesPossiveis { infracao := ⟨1, "vv"⟩, reincidente := true } = [⟨.suspensaoCOA, 12⟩] := by decide

/-- h) of n.º 1 (licence up to 6 months) and h) of n.º 2 (up to 3 months) are different cases. -/
theorem h_n1_e_n2 :
    sancoesPossiveis { infracao := ⟨1, "h"⟩, reincidente := false } = [⟨.suspensaoLicencaPiloto, 6⟩] ∧
    sancoesPossiveis { infracao := ⟨2, "h"⟩, reincidente := false } = [⟨.suspensaoLicencaPiloto, 3⟩] := by decide

/-- The coimas split is exhaustive: State plus INAC equals the total. -/
theorem repartir_soma (t : Law.Cents) : (repartirCoimas t).1 + (repartirCoimas t).2 = t := by
  have h : ∀ x : Int, x * 60 / 100 + (x - x * 60 / 100) = x := by intro x; omega
  exact h t

example : repartirCoimas 100000 = (60000, 40000) := by decide

/-- The decree enters into force on 2003-12-14, before art. 59 n.º 4 applies. -/
theorem vigor_289 : entradaEmVigor dataPublicacao = ⟨2003, 12, 14⟩ ∧
    art59n4EmVigor ⟨2004, 12, 31⟩ = false ∧ art59n4EmVigor ⟨2005, 1, 1⟩ = true := by decide +kernel

end Law.Acts.DL_289_2003.P002
