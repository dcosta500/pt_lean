import Law.Penal.Frames
import Law.Civil.GeralObrigacoes

/-!
# Código Penal: crimes against companion animals (DL 48/1995 [corpo], arts. 387, 388, 388-A)

## Formalized
* art. 387 (vigor 2020-10-01): killing and mistreating a companion animal, with the qualified forms, the
  indicative circumstances of n.º 5 and the subsidiarity clauses of n.ºs 1 and 4.
* art. 388 (vigor 2020-10-01): abandonment, and the aggravation for danger to the animal's life.
* art. 388-A (vigor 2020-10-01): accessory penalties, their maximum length and where the count starts.

## Modelling choices and readings
* Durations of prison are in days with the convention of `Law.Penal.Frames` (month = 30, year = 360), under
  which every "um terço" here is a whole number. The accessory penalties use calendar dates
  (`Law.Civil.GeralObrigacoes.addYears`, i.e. the rule of art. 279 c) of the Código Civil).
* "até seis meses" / "até 60 dias" state no minimum: the general minima of arts. 41 and 47 (1 month, 10
  fine days) are used.
* Inputs left to the court or to other articles: whether the animal is a companion animal (art. 389), whether
  there was a "motivo legítimo", "especial censurabilidade ou perversidade", and intent ("dolo": art. 13
  punishes negligence only where the law says so, and these articles do not).
* "pena de prisão … ou … multa": the aggravation by one third applies to the maximum of both alternatives.
  Art. 388 n.º 2 says only "o limite da pena"; since n.º 1 states only upper limits, this is read as the maximum.
* "se pena mais grave lhe não couber por força de outra disposição legal": "mais grave" is read as a higher
  maximum of the prison frame. The clause is written in n.ºs 1 and 4; it is carried over to n.º 2, which only
  modifies the penalty "referida no número anterior". N.º 3 has no such clause, so for n.º 3 and art. 388 the
  function returns the article's own penalty and the general rules on concurrence of crimes are left out.

## Findings
* `queixa_baixa_minimo_morte` (with `morte_animal_alheio_dano`): killing somebody else's companion animal is
  also "dano" (art. 212 n.º 1, which covers "animal alheios"), whose maximum is higher (3 years) but which has
  no special minimum. Through the subsidiarity clause the dano penalty displaces that of art. 387, so the minimum
  drops from 6 months to 1 month of prison, and from 60 to 10 fine days, for the killing of an owned animal
  compared with a stray or the offender's own, and only when the owner files the complaint that art. 212 n.º 3
  requires. Depends on "mais grave" meaning the higher maximum (not the minimum or the whole frame), on the displaced
  minimum not being kept, and, for the aggravated killing of n.º 2, on the clause of n.º 1 carrying over. Only
  simple dano is covered. Another reading is that the abstract dano penalty displaces art. 387 even without a
  complaint; this file keeps the dano penalty available only with the complaint.

Not a finding, but a reading that matters: `acessoria_bcd_esgotada` / `acessoria_duas_leituras`. Art. 388-A n.º 2
counts the three years from the "decisão condenatória". If that is the first conviction, rather than the final one,
the time spent on appeal consumes the penalty.

## Left out
* Art. 389 (the definition of companion animal), choice of the concrete penalty, substitution of prison,
  concurrence of crimes outside the subsidiarity clauses, and dano qualificado (art. 213).
* Attribution of the result in art. 387 n.º 4 and art. 388 n.º 2 is part of the corresponding input.
-/

namespace Law.Acts.DL_48_1995.P009
open Law Law.Penal.Frames
open Law.Civil.GeralObrigacoes (addYears addMonths)

/-- An alternative penalty "prisão … ou multa …": limits of the prison in days (month = 30, year = 360)
and limits of the fine in day-units. -/
structure Moldura where
  prisaoMin : Nat
  prisaoMax : Nat
  multaMin : Nat
  multaMax : Nat
  deriving DecidableEq, Repr

/-- "o limite máximo da pena … é agravado em um terço": both alternatives, maxima only. -/
def Moldura.agravaMaximo (p : Moldura) : Moldura :=
  { p with prisaoMax := p.prisaoMax + p.prisaoMax / 3, multaMax := p.multaMax + p.multaMax / 3 }

/-- `p` is heavier than `q`: its prison maximum is higher (reading of "pena mais grave"). -/
def Moldura.maisGrave (p q : Moldura) : Bool := decide (q.prisaoMax < p.prisaoMax)

/-! ## Art. 387 -/

/-- What the agent did to the animal. -/
inductive Conduta
  /-- "matar animal de companhia" (n.º 1) -/
  | matar
  /-- "infligir dor, sofrimento ou quaisquer outros maus tratos físicos" (n.º 3) -/
  | maltratar
  deriving DecidableEq, Repr

/-- The facts on which art. 387 depends. The last four fields concern n.ºs 2 and 4. -/
structure Facto387 where
  conduta : Conduta
  /-- companion animal in the sense of art. 389 -/
  animalDeCompanhia : Bool
  /-- intent (art. 13; art. 387 does not punish negligence) -/
  dolo : Bool
  /-- "motivo legítimo" -/
  motivoLegitimo : Bool
  /-- n.º 4: the mistreatment resulted in "a morte do animal" -/
  resultouMorte : Bool
  /-- n.º 4: "a privação de importante órgão ou membro" -/
  resultouPrivacaoOrgaoOuMembro : Bool
  /-- n.º 4: "a afetação grave e permanente da sua capacidade de locomoção" -/
  resultouAfetacaoLocomocao : Bool
  /-- n.ºs 2 and 4: circumstances that reveal "especial censurabilidade ou perversidade" (court's judgment,
  see `IndiciosN5`) -/
  especialCensurabilidade : Bool
  deriving DecidableEq, Repr

/-- The circumstances listed in art. 387 n.º 5. -/
structure IndiciosN5 where
  /-- a) "especial crueldade, designadamente por empregar tortura ou ato de crueldade que aumente o
  sofrimento do animal" -/
  especialCrueldade : Bool
  /-- b) "armas, instrumentos, objetos ou quaisquer meios e métodos insidiosos ou particularmente perigosos" -/
  meiosInsidiososOuPerigosos : Bool
  /-- c) "avidez, pelo prazer de matar ou de causar sofrimento, para excitação ou por qualquer motivo torpe ou
  fútil" -/
  motivoTorpeOuFutil : Bool
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 387 n.º 5 (vigor 2020-10-01). A listed circumstance is present.

"É suscetível de revelar … entre outras": the list is neither exhaustive nor automatic. A listed circumstance may
fail to reveal special censurability and an unlisted one may reveal it, so this value informs the court's
judgment `Facto387.especialCensurabilidade` but does not determine it. -/
def IndiciosN5.suscetivelDeRevelar (i : IndiciosN5) : Bool :=
  i.especialCrueldade || i.meiosInsidiososOuPerigosos || i.motivoTorpeOuFutil

/-- The paragraph of art. 387 that applies. -/
inductive Numero387 | n1 | n2 | n3 | n4
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 387 n.ºs 1, 2, 3 e 4 (vigor 2020-10-01). Which paragraph punishes the facts, if any.

Killing: n.º 1, or n.º 2 with special censurability. Mistreating: n.º 3, or n.º 4 when one of the three serious
results follows or there is special censurability. Nothing applies if the animal is not a companion animal, if
there is a legitimate motive, or without intent. -/
def numero387 (f : Facto387) : Option Numero387 :=
  if f.animalDeCompanhia && f.dolo && !f.motivoLegitimo then
    match f.conduta with
    | .matar => if f.especialCensurabilidade then some .n2 else some .n1
    | .maltratar =>
      if f.resultouMorte || f.resultouPrivacaoOrgaoOuMembro || f.resultouAfetacaoLocomocao
          || f.especialCensurabilidade then some .n4 else some .n3
  else none

/-- Source: DL 48/1995 [corpo] art. 387 n.ºs 1, 2, 3 e 4 (vigor 2020-10-01). The penalty stated in each paragraph.

N.º 1 and n.º 4: prison 6 months to 2 years or fine of 60 to 240 days. N.º 2: the same with the maximum raised by
one third. N.º 3: prison 6 months to 1 year or fine of 60 to 120 days. -/
def moldura387 : Numero387 → Moldura
  | .n1 => ⟨6 * month, 2 * year, 60, 240⟩
  | .n2 => Moldura.agravaMaximo ⟨6 * month, 2 * year, 60, 240⟩
  | .n3 => ⟨6 * month, 1 * year, 60, 120⟩
  | .n4 => ⟨6 * month, 2 * year, 60, 240⟩

/-- Source: DL 48/1995 [corpo] art. 387 n.ºs 1, 2 e 4 (vigor 2020-10-01). Whether the penalty yields to a heavier one.

"se pena mais grave lhe não couber por força de outra disposição legal" is written in n.ºs 1 and 4 and carried
over to n.º 2 (reading, see the header); n.º 3 does not contain it. -/
def subsidiario387 : Numero387 → Bool
  | .n1 | .n2 | .n4 => true
  | .n3 => false

/-- Source: DL 48/1995 [corpo] art. 387 n.ºs 1 a 4 (vigor 2020-10-01). Penalty applicable to facts punished by the article.

`outra` is the heaviest penalty that another provision attaches to the same facts, if any. It replaces the
article's own penalty only where the subsidiarity clause exists and only if it is heavier. -/
def pena387 (f : Facto387) (outra : Option Moldura) : Option Moldura :=
  (numero387 f).map fun n =>
    match outra with
    | some o => if subsidiario387 n && o.maisGrave (moldura387 n) then o else moldura387 n
    | none => moldura387 n

/-- The aggravated killing reaches 2 years and 8 months of prison or 320 fine days; its minimum is unchanged. -/
theorem moldura387_n2 : moldura387 .n2 = ⟨6 * month, 2 * year + 8 * month, 60, 320⟩ := by decide

/-- Under n.º 4 the grounds do not add up: once mistreatment has one of the serious results, special
censurability changes nothing in the frame, whatever other penalty exists. (For killing it raises the maximum.) -/
theorem n4_nao_acumula (f : Facto387) (outra : Option Moldura) (hc : f.conduta = .maltratar)
    (hr : (f.resultouMorte || f.resultouPrivacaoOrgaoOuMembro || f.resultouAfetacaoLocomocao) = true) :
    pena387 { f with especialCensurabilidade := true } outra
      = pena387 { f with especialCensurabilidade := false } outra := by
  simp [pena387, numero387, hc, hr]

/-! ## Interaction with dano (art. 212) -/

/-- Frame of simple dano, "pena de prisão até três anos ou com pena de multa" (cf. art. 212 n.º 1 of the same
code), with the general minima and the general fine maximum of arts. 41 and 47. -/
def molduraDano : Moldura := ⟨prisonMin, 3 * year, fineMin, fineMax⟩

/-- The other penalty available for destroying an animal: dano requires that the animal belong to someone else
("animal alheios") and a complaint (cf. art. 212 n.ºs 1 and 3). -/
def outraPorDano (alheio queixa : Bool) : Option Moldura :=
  if alheio && queixa then some molduraDano else none

/-- Dano is heavier than every paragraph of art. 387, the aggravated killing included, so for a killing of
another person's animal with a complaint the dano frame always displaces that of art. 387. -/
theorem morte_animal_alheio_dano (f : Facto387) (hc : f.conduta = .matar) (hp : (numero387 f).isSome) :
    pena387 f (outraPorDano true true) = some molduraDano := by
  rcases f with ⟨c, a, d, m, r1, r2, r3, e⟩
  subst hc
  revert hp
  cases a <;> cases d <;> cases m <;> cases e <;> simp [numero387] <;> decide +revert

/-- **Finding.** For every punishable killing, the complaint of the owner lowers both minima (6 months to 1 month
of prison; 60 to 10 fine days) while raising the prison and fine maxima. Without a complaint, or if the animal is
a stray or the offender's own, the higher minima of art. 387 apply. -/
theorem queixa_baixa_minimo_morte (f : Facto387) (hc : f.conduta = .matar) (hp : (numero387 f).isSome) :
    ∃ sem com, pena387 f (outraPorDano true false) = some sem ∧
      pena387 f (outraPorDano false true) = some sem ∧
      pena387 f (outraPorDano true true) = some com ∧
      sem.prisaoMin = 6 * month ∧ com.prisaoMin = 1 * month ∧ sem.multaMin = 60 ∧ com.multaMin = 10 ∧
      sem.prisaoMax < com.prisaoMax ∧ sem.multaMax < com.multaMax := by
  rw [morte_animal_alheio_dano f hc hp]
  rcases f with ⟨c, a, d, m, r1, r2, r3, e⟩
  subst hc
  revert hp
  cases a <;> cases d <;> cases m <;> cases e <;> simp [numero387, pena387, outraPorDano] <;> decide +revert

/-! ## Art. 388 -/

/-- The facts on which art. 388 depends. -/
structure Facto388 where
  /-- companion animal in the sense of art. 389 -/
  animalDeCompanhia : Bool
  /-- intent (art. 13) -/
  dolo : Bool
  /-- "dever de guardar" -/
  deverGuardar : Bool
  /-- "dever de … vigiar" -/
  deverVigiar : Bool
  /-- "dever de … assistir" -/
  deverAssistir : Bool
  /-- "o abandonar" -/
  abandonou : Bool
  /-- "pondo desse modo em perigo a sua alimentação e a prestação de cuidados que lhe são devidos" -/
  perigoAlimentacaoECuidados : Bool
  /-- n.º 2: "resultar perigo para a vida do animal" -/
  perigoVida : Bool
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 388 n.º 1 (vigor 2020-10-01). Prison up to 6 months or fine up to 60 days.

The minima are the general ones (1 month, 10 days), because the article states none. -/
def moldura388 : Moldura := ⟨prisonMin, 6 * month, fineMin, 60⟩

/-- Source: DL 48/1995 [corpo] art. 388 n.ºs 1 e 2 (vigor 2020-10-01). Penalty for abandoning a companion animal.

It requires a duty to guard, watch or assist, the abandonment, and the resulting danger to food and care. Danger
to the animal's life raises the maximum by one third. `none` means art. 388 does not punish the facts. -/
def pena388 (f : Facto388) : Option Moldura :=
  if f.animalDeCompanhia && f.dolo && (f.deverGuardar || f.deverVigiar || f.deverAssistir)
      && f.abandonou && f.perigoAlimentacaoECuidados then
    some (if f.perigoVida then moldura388.agravaMaximo else moldura388)
  else none

/-- The aggravated abandonment: up to 8 months of prison or 80 fine days. -/
theorem moldura388_agravada : moldura388.agravaMaximo = ⟨1 * month, 8 * month, 10, 80⟩ := by decide

/-- No attempt at any of these crimes is punishable: neither article provides for it, and every maximum,
aggravated ones included, stays at or below the 3 years that art. 23 n.º 1 requires to be exceeded. -/
theorem tentativa_nunca_punivel :
    (∀ n, ¬ attemptPunishable (moldura387 n).prisaoMax) ∧
    (∀ f p, pena388 f = some p → ¬ attemptPunishable p.prisaoMax) := by
  constructor
  · intro n; cases n <;> simp [attemptPunishable, moldura387, Moldura.agravaMaximo, year]
  · intro f p h
    unfold pena388 at h
    split at h
    · injection h with h
      subst h
      split <;> simp [attemptPunishable, moldura388, Moldura.agravaMaximo, year, month]
    · cases h

/-- Limitation of proceedings (art. 118 n.º 1 c) and d)): 5 years for every form of art. 387, 2 years for
abandonment even when aggravated. Simple mistreatment reaches the 5-year bracket exactly at its threshold. -/
theorem prescricao :
    (∀ n, presc118 (moldura387 n).prisaoMax = 5) ∧ presc118 moldura388.prisaoMax = 2 ∧
    presc118 moldura388.agravaMaximo.prisaoMax = 2 ∧ (moldura387 .n3).prisaoMax = 1 * year := by
  refine ⟨?_, by decide, by decide, by decide⟩
  intro n; cases n <;> decide

/-! ## Art. 388-A -/

/-- Source: DL 48/1995 [corpo] art. 388-A n.º 1 (vigor 2020-10-01). The four accessory penalties. -/
inductive PenaAcessoria
  /-- a) "Privação do direito de detenção de animais de companhia" -/
  | privacaoDetencao
  /-- b) "Privação do direito de participar em feiras, mercados, exposições ou concursos relacionados com
  animais de companhia" -/
  | privacaoFeirasEConcursos
  /-- c) "Encerramento de estabelecimento relacionado com animais de companhia cujo funcionamento esteja
  sujeito a autorização ou licença administrativa" -/
  | encerramentoEstabelecimento
  /-- d) "Suspensão de permissões administrativas, incluindo autorizações, licenças e alvarás, relacionadas com
  animais de companhia" -/
  | suspensaoPermissoes
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 388-A n.º 1 a) e n.º 2 (vigor 2020-10-01). Maximum length in years: 6 for a), 3 for b), c) and d). -/
def duracaoMaximaAnos : PenaAcessoria → Nat
  | .privacaoDetencao => 6
  | .privacaoFeirasEConcursos | .encerramentoEstabelecimento | .suspensaoPermissoes => 3

/-- Source: DL 48/1995 [corpo] art. 388-A n.º 1 a) e n.º 2 (vigor 2020-10-01). Last day on which the accessory penalty may run.

For b), c) and d) the three years are "contados a partir da decisão condenatória". For a) the text gives no starting
point, so the six years are counted from `inicio`, the day the deprivation actually begins. -/
def ultimoDia (p : PenaAcessoria) (decisaoCondenatoria inicio : Date) : Date :=
  match p with
  | .privacaoDetencao => addYears inicio (duracaoMaximaAnos p)
  | _ => addYears decisaoCondenatoria (duracaoMaximaAnos p)

/-- Source: DL 48/1995 [corpo] art. 388-A n.ºs 1 e 2 (vigor 2020-10-01). Whether an accessory penalty from `inicio` to `fim` is allowed.

It is cumulative with the main penalty, so it presupposes punishment for a crime of art. 387 or art. 388 (`punido`). It
is optional ("podem ser aplicadas"): `gravidadeECulpa` is the court's judgment that this penalty fits "a gravidade
do ilícito e a culpa do agente". `licenciado` matters only for c): the establishment relates to companion animals
and needs an administrative authorisation or licence. Several of the four may be imposed together. -/
def acessoriaAdmissivel (p : PenaAcessoria) (punido gravidadeECulpa licenciado : Bool)
    (decisaoCondenatoria inicio fim : Date) : Bool :=
  punido && gravidadeECulpa && (p != .encerramentoEstabelecimento || licenciado)
    && decide (inicio ≤ fim) && decide (fim ≤ ultimoDia p decisaoCondenatoria inicio)

/-- If b), c) or d) can only start after three years from the "decisão condenatória", no period at all is left:
every accessory penalty of these kinds is inadmissible. -/
theorem acessoria_bcd_esgotada (p : PenaAcessoria) (hp : p ≠ .privacaoDetencao) (x y l : Bool)
    (decisao inicio fim : Date) (h : addYears decisao 3 < inicio) :
    acessoriaAdmissivel p x y l decisao inicio fim = false := by
  have key : ¬ (inicio ≤ fim ∧ fim ≤ addYears decisao 3) := by
    intro ⟨h1, h2⟩
    exact absurd (Nat.lt_of_lt_of_le h (Nat.le_trans h1 h2)) (Nat.lt_irrefl _)
  cases p <;> simp_all [acessoriaAdmissivel, ultimoDia, duracaoMaximaAnos]

/-- The deprivation of the right to keep animals (a) is not consumed in this way: however late it starts, some
period is admissible. -/
theorem acessoria_a_nunca_esgotada (l : Bool) (decisao inicio : Date)
    (hv : Law.Civil.GeralObrigacoes.Valid inicio) :
    acessoriaAdmissivel .privacaoDetencao true true l decisao inicio (addYears inicio 6) = true := by
  have h : inicio ≤ addYears inicio 6 := Law.Civil.GeralObrigacoes.le_addMonths hv _
  have h' : addYears inicio 6 ≤ addYears inicio 6 := Nat.le_refl (addYears inicio 6).key
  simp [acessoriaAdmissivel, ultimoDia, duracaoMaximaAnos, h, h']

/-- Two readings of "decisão condenatória" for a conviction of 10 January 2022 that becomes final on 10 January
2024 (penal convictions are enforceable only once final, art. 467 n.º 1 of the Código de Processo Penal). Counted from
the first conviction, a suspension of licences must end by 10 January 2025, one year after it can start; counted
from the final one, by 10 January 2027. -/
theorem acessoria_duas_leituras :
    ultimoDia .suspensaoPermissoes ⟨2022, 1, 10⟩ ⟨2024, 1, 10⟩ = ⟨2025, 1, 10⟩ ∧
    ultimoDia .suspensaoPermissoes ⟨2024, 1, 10⟩ ⟨2024, 1, 10⟩ = ⟨2027, 1, 10⟩ := by decide

end Law.Acts.DL_48_1995.P009
