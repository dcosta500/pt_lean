import Law.Common
import Law.Civil.GeralObrigacoes

/-!
# DL 213/2004 (wine infractions): crimes, coimas, accessory sanctions, competence, data retention

## Articles formalized
4 (crime vs contraordenação; attempt and negligence always punishable as contraordenações), 7 (abnormal
wine products), 8 (usurpation of DO/IG), 9 (traffic of wine products), 10 (accessory penalties of crimes),
17 (tax contraordenações: coima frame), 19 (accessory sanctions of contraordenações), 20 (competence of
IVV / IVDP / IVM; destination of the coimas), 31 (retention of personal data), 35 (entry into force).

## Modelling choices and readings
* Prison is in months, fines in days. A frame with `prisaoMin = 0` means the article states no special
  minimum (the general minimum of the Código Penal applies, not encoded here: art. 4 n.º 2).
* `Resultado`: `pena p` (consummated crime), `tentativa p` (attempt declared punishable; the attenuation
  is left to the Código Penal, art. 4 n.º 2), `naoPrevista` (this diploma gives no penalty for that mode;
  whether general law punishes it is outside this file).
* Art. 7: "tendo conhecimento dessa anomalia" makes knowledge an element; the clause "salvo se o facto
  estiver previsto em tipo legal de crime que comine pena mais grave" is a `Bool` input that removes the
  penalty of art. 7. The grading criteria of n.º 2 are judgment and are left out. The article says
  nothing about attempt (`naoPrevista`).
* Art. 8 n.º 6 / art. 9 n.º 4 ("A tentativa é punível") are read as covering every number of the article.
  Negligence is provided only in art. 8 n.º 1.
* Art. 8 n.º 4 applies only "quando o agente seja o produtor das amostras aprovadas" (input).
* Mandatory forfeiture (arts. 8 n.º 3 and n.º 5, 9 n.º 3): `perdaObrigatoria`.
* Arts. 10 and 19: the periods of six months to two years (lines b) and c)) are encoded in months;
  line c) only for natural persons. Art. 19 n.º 1 needs "gravidade da contra-ordenação e a culpa do
  agente" (judgment input `justificada`); n.º 3 lets loss of products apply without any coima.
* Art. 17: coima "não inferior ao valor que deixou de ser tempestivamente cobrado, num mínimo de 200 € e
  num máximo de 100 000 €", in cents. Literal reading `art17Admissivel`; a capped reading
  `art17AdmissivelCap` (floor = the unpaid amount, at least 200 €, at most 100 000 €) is given for comparison.
* Art. 20: `competentesLiteral` applies n.ºs 1 to 3 as written; `competentesCorrigido` reads n.º 3 as
  "vinhos ... dessa Região com DO ou IG" (Madeira), parallel to n.º 2.
* Art. 31: retention runs five years from collection, or from the end of execution of the sanctions when
  there is one (the later of the two dates). Years added with `Law.Civil.GeralObrigacoes.addYears`.
* Art. 35: "30 dias após a sua publicação" (publication 2004-08-23, from the DB header) is counted as
  30 calendar days later.

## Findings
* `art17_moldura_vazia`, `art17_cap_unico`: depends on the reading. Art. 17 punishes with a «coima
  de montante não inferior ao valor que deixou de ser tempestivamente cobrado, num mínimo de (euro)
  200 e num máximo de (euro) 100000». It does not say which limit yields when the unpaid amount
  exceeds 100 000 €.
  - the floor and the ceiling both bind: above 100 000 € no coima satisfies the two, and the
    infraction cannot be punished;
  - the ceiling prevails (`art17AdmissivelCap`): the only coima is then 100 000 €. No defect.
* `art20_literal_douro_doig_ivdp_e_ivm`, `art20_literal_doig_sem_ivv`: art. 20 n.º 3 gives the IVM
  the cases that «respeitem aos vinhos ou produtos vitivinícolas com DO ou IG». Only the missing
  words are claimed: n.º 2 has «dessa Região» in the same place, and n.º 3 has not. That the IVM
  gets every DO/IG case of the country, or that the Douro ones have two competent bodies, is not
  claimed: n.º 1 has the general rule (IVV), n.º 2 the Douro (IVDP), and n.º 3 is its parallel for
  the Região Autónoma da Madeira. With the words, each case has one competent body
  (`art20_corrigido_unico`).

## Notes
* Art. 4 n.º 3 sends attempt and negligence to the RJCE; the RJCE rules (e.g. any reduction for
  negligence) were not read and are not encoded: `punivelCO` records only that they are punishable.
* Art. 20 n.ºs 4–6 (cooperation, participation in appeals, RJCE distribution) carry no decidable rule;
  only n.º 7 (coimas collected in the autonomous regions are regional revenue) is encoded.

## Left out
Art. 7 n.º 2 grading; the Código Penal minima and attempt attenuation; art. 28 (contents of the file) is
triaged as organisational.
-/

namespace Law.Acts.DL_213_2004.P007
open Law Law.Date
open Law.Civil.GeralObrigacoes (addYears addMonths WF wf_addMonths addMonths_mono)

/-! ## Art. 4.º -/

/-- Source: DL 213/2004 [corpo] art. 4 n.º 1 (vigor 2021-07-28). Infractions are crimes (cap. II) or contraordenações (cap. III). -/
inductive Infracao | crime | contraordenacao
  deriving DecidableEq, Repr

/-- Mode of commission. -/
inductive Modo | consumado | tentativa | negligencia
  deriving DecidableEq, Repr

/-- Source: DL 213/2004 [corpo] art. 4 n.º 3 (vigor 2021-07-28). Contraordenações: attempt and negligence are always punishable (terms of the RJCE). -/
def punivelCO (_m : Modo) : Bool := true

/-! ## Crimes: arts. 7.º to 9.º -/

/-- A criminal frame: prison in months, optional alternative fine in days. -/
structure Pena where
  prisaoMin : Nat
  prisaoMax : Nat
  multaMaxDias : Option Nat := none
  deriving DecidableEq, Repr

/-- Outcome of a crime type for a given mode. -/
inductive Resultado
  | pena (p : Pena)
  | tentativa (p : Pena)
  | naoPrevista
  deriving DecidableEq, Repr

/-- Facts of art. 7.º -/
structure Art7 where
  condutaTipica : Bool          -- produce, prepare, hold, transport, sell, ...
  produtoAnormal : Bool         -- abnormal or of nature/quality/quantity other than announced
  conhecimento : Bool           -- "tendo conhecimento dessa anomalia"
  tipoMaisGrave : Bool          -- fact covered by a crime with a more serious penalty
  modo : Modo

/-- Source: DL 213/2004 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Prison up to 3 years or fine up to 150 days, with knowledge, unless a more serious crime applies. -/
def art7 (f : Art7) : Option Resultado :=
  if f.condutaTipica && f.produtoAnormal && f.conhecimento && !f.tipoMaisGrave then
    match f.modo with
    | .consumado => some (.pena ⟨0, 36, some 150⟩)
    | _ => some .naoPrevista
  else none

/-- The crime types of arts. 8.º and 9.º -/
inductive Tipo89
  | art8n1   -- use of a DO/IG without right
  | art8n2   -- selling etc. as DO/IG, intent of illegitimate benefit
  | art8n3   -- transport, knowing the unlawful destination
  | art8n4   -- marketing with characteristics other than the approved samples, by the producer
  | art9n1   -- traffic from outside a demarcated region
  | art9n2   -- transport, knowing the unlawful destination
  deriving DecidableEq, Repr

/-- Source: DL 213/2004 [corpo] art. 8 n.º 1, n.º 2, n.º 3, n.º 4 (vigor 1900-01-01). Frames of the consummated crimes of art. 8. -/
def frame8 : Tipo89 → Pena
  | .art8n1 => ⟨6, 48, none⟩
  | .art8n2 => ⟨6, 48, none⟩
  | .art8n3 => ⟨0, 24, none⟩
  | .art8n4 => ⟨0, 24, none⟩
  /- Source: DL 213/2004 [corpo] art. 9 n.º 1, n.º 2 (vigor 1900-01-01). -/
  | .art9n1 => ⟨6, 48, none⟩
  | .art9n2 => ⟨0, 24, none⟩

/-- Source: DL 213/2004 [corpo] art. 9 n.º 1, n.º 2 (vigor 1900-01-01). Frames of art. 9: 6 months–4 years (traffic), up to 2 years (transport). -/
def frame9 (t : Tipo89) : Pena := frame8 t

/-- Facts for arts. 8.º and 9.º -/
structure Facto89 where
  tipo : Tipo89
  elementos : Bool              -- objective and subjective elements of the number (intent, knowledge, ...)
  agenteProdutorAmostras : Bool -- art. 8 n.º 4
  modo : Modo

/-- Source: DL 213/2004 [corpo] art. 8 n.º 1, n.º 4, n.º 6; art. 9 n.º 4 (vigor 1900-01-01). Negligence only for n.º 1 (up to 2 years); n.º 4 only if the agent produced the approved samples; attempt punishable. -/
def art89 (f : Facto89) : Option Resultado :=
  if !f.elementos then none
  else if f.tipo = .art8n4 && !f.agenteProdutorAmostras then none
  else match f.modo with
    | .consumado => some (.pena (frame8 f.tipo))
    /- Source: DL 213/2004 [corpo] art. 9 n.º 4 (vigor 1900-01-01). Attempt punishable. -/
    | .tentativa => some (.tentativa (frame8 f.tipo))
    | .negligencia => if f.tipo = .art8n1 then some (.pena ⟨0, 24, none⟩) else some .naoPrevista

/-- What is lost to the State on top of the penalty. -/
inductive Perda | produtos | meiosTransporte
  deriving DecidableEq, Repr

/-- Source: DL 213/2004 [corpo] art. 8 n.º 3, n.º 5 (vigor 1900-01-01). Mandatory forfeiture of the wine products; also of the means of transport for n.º 3. -/
def perdaObrigatoria : Tipo89 → List Perda
  | .art8n3 => [.produtos, .meiosTransporte]
  | .art8n1 | .art8n2 | .art8n4 => [.produtos]
  /- Source: DL 213/2004 [corpo] art. 9 n.º 3 (vigor 1900-01-01). -/
  | .art9n1 | .art9n2 => [.produtos, .meiosTransporte]

/-- Source: DL 213/2004 [corpo] art. 9 n.º 3 (vigor 1900-01-01). Every crime of art. 9 forfeits means of transport and products. -/
def perda9 (t : Tipo89) : List Perda := perdaObrigatoria t

/-! ## Accessory penalties and sanctions: arts. 10.º and 19.º -/

/-- Lines a) to e) of arts. 10.º and 19.º n.º 1. -/
inductive Acessoria | perda | interdicao | inibicao | encerramento | publicacao
  deriving DecidableEq, Repr

/-- Lines b) and c) carry a period of six months to two years. -/
def periodoOk : Acessoria → Option Nat → Bool
  | .interdicao, some m => 6 ≤ m && m ≤ 24
  | .inibicao, some m => 6 ≤ m && m ≤ 24
  | .interdicao, none => false
  | .inibicao, none => false
  | _, none => true
  | _, some _ => false

/-- Source: DL 213/2004 [corpo] art. 10 (vigor 1900-01-01). Accessory penalty jointly with a criminal penalty; b), c) 6 months–2 years; c) only for natural persons. -/
def art10Admissivel (penaAplicada singular : Bool) (a : Acessoria) (meses : Option Nat) : Bool :=
  penaAplicada && periodoOk a meses && (a != .inibicao || singular)

/-- Source: DL 213/2004 [corpo] art. 19 n.º 1, n.º 3 (vigor 2021-07-28). Accessory sanction with a coima if justified by gravity and guilt; loss of products also without coima when the wine was produced in violation. -/
def art19Admissivel (coimaAplicada justificada singular producaoEmViolacao : Bool)
    (a : Acessoria) (meses : Option Nat) : Bool :=
  periodoOk a meses && (a != .inibicao || singular) &&
    ((coimaAplicada && justificada) || (a = .perda && producaoEmViolacao))

/-! ## Art. 17.º: tax contraordenações -/

/-- Source: DL 213/2004 [corpo] art. 17 (vigor 1900-01-01). Minimum 200 €, in cents. -/
def art17Min : Cents := 20000
/-- Source: DL 213/2004 [corpo] art. 17 (vigor 1900-01-01). Maximum 100 000 €, in cents. -/
def art17Max : Cents := 10000000

/-- Source: DL 213/2004 [corpo] art. 17 (vigor 1900-01-01). Literal frame: at least the unpaid amount and 200 €, at most 100 000 €. -/
def art17Admissivel (valorEmFalta coima : Cents) : Prop :=
  valorEmFalta ≤ coima ∧ art17Min ≤ coima ∧ coima ≤ art17Max

/-- Capped reading: the floor is the unpaid amount (at least 200 €), but never above the ceiling. -/
def art17PisoCap (valorEmFalta : Cents) : Cents :=
  if valorEmFalta ≤ art17Min then art17Min
  else if valorEmFalta ≤ art17Max then valorEmFalta else art17Max

/-- Capped reading of art. 17. -/
def art17AdmissivelCap (valorEmFalta coima : Cents) : Prop :=
  art17PisoCap valorEmFalta ≤ coima ∧ coima ≤ art17Max

/-- Finding that depends on the reading: if the floor and the ceiling of art. 17 both bind, above
100 000 € unpaid the frame is empty. No defect if the ceiling prevails (`art17_cap_unico`). -/
theorem art17_moldura_vazia (v : Int) (hv : art17Max < v) : ∀ c, ¬ art17Admissivel v c := by
  intro c ⟨h1, _, h3⟩
  unfold art17Max at *
  simp only [Cents] at *
  omega

/-- Up to 100 000 € the literal frame is non-empty (the ceiling itself is admissible). -/
theorem art17_moldura_nao_vazia (v : Int) (hv : v ≤ art17Max) : art17Admissivel v art17Max := by
  unfold art17Admissivel art17Min art17Max at *
  simp only [Cents] at *
  omega

/-- On the other reading, in which the ceiling prevails, above it the only coima is 100 000 €. -/
theorem art17_cap_unico (v c : Int) (hv : art17Max < v) :
    art17AdmissivelCap v c ↔ c = art17Max := by
  unfold art17AdmissivelCap art17PisoCap art17Min art17Max at *
  simp only [Cents] at *
  have h1 : ¬ v ≤ 20000 := by omega
  have h2 : ¬ v ≤ 10000000 := by omega
  simp only [h1, h2, if_false]
  omega

/-- The two readings agree whenever the unpaid amount is within the ceiling. -/
theorem art17_leituras_coincidem (v c : Int) (hv : v ≤ art17Max) :
    art17Admissivel v c ↔ art17AdmissivelCap v c := by
  unfold art17Admissivel art17AdmissivelCap art17PisoCap art17Min art17Max at *
  simp only [Cents] at *
  by_cases h : v ≤ 20000
  · simp only [h, if_true]; omega
  · simp only [h, hv, if_false, if_true]; omega

/-! ## Art. 20.º: competence -/

/-- Bodies competent to instruct and decide. -/
inductive Entidade | IVV | IVDP | IVM
  deriving DecidableEq, Repr

/-- Facts relevant to art. 20.º -/
structure Caso20 where
  praticadaDouro : Bool      -- committed in the Região Demarcada do Douro
  praticadaMadeira : Bool    -- committed in the Região Autónoma da Madeira
  vinhoDOIG : Bool           -- concerns wine products with DO or IG
  vinhoDouro : Bool          -- those products are from the Douro region
  vinhoMadeira : Bool        -- those products are from Madeira

/-- Source: DL 213/2004 [corpo] art. 20 n.º 1, n.º 2, n.º 3 (vigor 2021-07-28). Allocation to the
letter, without «dessa Região» in n.º 3: IVV by default; IVDP for Douro; IVM for Madeira or any
DO/IG wine. Not claimed as the law: see `competentesCorrigido`. -/
def competentesLiteral (c : Caso20) : List Entidade :=
  let ivdp := c.praticadaDouro || (c.vinhoDOIG && c.vinhoDouro)
  let ivm := c.praticadaMadeira || c.vinhoDOIG
  let l := (if ivdp then [Entidade.IVDP] else []) ++ (if ivm then [Entidade.IVM] else [])
  if l.isEmpty then [Entidade.IVV] else l

/-- Corrected reading of n.º 3: "vinhos ... dessa Região com DO ou IG". -/
def competentesCorrigido (c : Caso20) : List Entidade :=
  let ivdp := c.praticadaDouro || (c.vinhoDOIG && c.vinhoDouro)
  let ivm := c.praticadaMadeira || (c.vinhoDOIG && c.vinhoMadeira)
  let l := (if ivdp then [Entidade.IVDP] else []) ++ (if ivm then [Entidade.IVM] else [])
  if l.isEmpty then [Entidade.IVV] else l

/-- A consistent case: the wine has one origin, the place is in at most one region. -/
def coerente (c : Caso20) : Bool :=
  !(c.praticadaDouro && c.praticadaMadeira) && !(c.vinhoDouro && c.vinhoMadeira) &&
  !(c.praticadaDouro && c.vinhoMadeira) && !(c.praticadaMadeira && c.vinhoDouro)

/-- Finding (missing words only): without «dessa Região» in n.º 3, a Douro DO/IG case would go to
both IVDP and IVM. That it does is not claimed: n.º 3 is the parallel of n.º 2 for Madeira. -/
theorem art20_literal_douro_doig_ivdp_e_ivm :
    competentesLiteral ⟨true, false, true, true, false⟩ = [.IVDP, .IVM] := by decide

/-- The same missing words: without them the IVV would never be competent for a DO/IG wine. -/
theorem art20_literal_doig_sem_ivv (c : Caso20) (h : c.vinhoDOIG = true) :
    Entidade.IVV ∉ competentesLiteral c := by
  cases c with
  | mk a b d e f => cases a <;> cases b <;> cases e <;> cases f <;> simp_all [competentesLiteral]

/-- With "dessa Região" read in, every consistent case has exactly one competent body. -/
theorem art20_corrigido_unico (c : Caso20) (h : coerente c = true) :
    (competentesCorrigido c).length = 1 := by
  cases c with
  | mk a b d e f =>
    cases a <;> cases b <;> cases d <;> cases e <;> cases f <;> simp_all [competentesCorrigido, coerente]

/-- Source: DL 213/2004 [corpo] art. 20 n.º 7 (vigor 2021-07-28). Coimas collected in the autonomous regions are their own revenue. -/
def receitaPropriaRegional (cobradaRegiaoAutonoma : Bool) : Bool := cobradaRegiaoAutonoma

/-! ## Art. 31.º: retention of personal data -/

/-- Source: DL 213/2004 [corpo] art. 31 (vigor 1900-01-01). Data kept for five years after collection or after the end of execution of the sanctions (the later date). -/
def fimConservacao (recolha : Date) (fimExecucao : Option Date) : Date :=
  match fimExecucao with
  | some e => addYears (if recolha ≤ e then e else recolha) 5
  | none => addYears recolha 5

/-- Retention never ends before five years from collection. -/
theorem conservacao_minima (r : Date) (e : Option Date) (hr : WF r)
    (he : ∀ x, e = some x → WF x) : addYears r 5 ≤ fimConservacao r e := by
  cases e with
  | none => exact Nat.le_refl _
  | some x =>
    simp only [fimConservacao, addYears]
    split
    · next h => exact addMonths_mono hr (he x rfl) h _
    · exact Nat.le_refl _

/-! ## Art. 35.º: entry into force -/

/-- Source: DL 213/2004 [corpo] art. 35 (vigor 1900-01-01). In force 30 days after publication (DR of 2004-08-23). -/
def entradaEmVigor : Date := addDays ⟨2004, 8, 23⟩ 30

/-- 30 days after 2004-08-23 is 2004-09-22. -/
theorem entradaEmVigor_data : entradaEmVigor = ⟨2004, 9, 22⟩ := by decide

/-- Art. 4 n.º 3 vs the crimes: negligence is always punishable as a contraordenação, but among the
crimes of arts. 8–9 only usurpation (art. 8 n.º 1) has a negligent form. -/
theorem negligencia_so_art8n1 (t : Tipo89) (p : Bool) :
    (∃ q, art89 ⟨t, true, p, .negligencia⟩ = some (.pena q)) → t = .art8n1 := by
  cases t <;> cases p <;> simp [art89]

end Law.Acts.DL_213_2004.P007
