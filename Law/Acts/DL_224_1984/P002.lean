import Law.Common

/-!
# Código do Registo Predial (DL 224/84) — batch 002: recursos, impugnações, reforma, preparos, prazos, emolumentos

## Formalized
All 25 articles of the batch (`DL 224/1984 [decreto]`): 117-J, 117-L, 119, 127, 129, 130, 131, 131-A, 131-B, 131-C,
132-A, 137, 138, 141, 142-A, 144, 145, 147, 147-C, 148, 151, 155; and two articles of the annex
(`DL 224/1984 [anexo]`): 2 (emolumento por inscrição) and 9 (urgência).

## Modelling choices
* Time limits follow article 155: the limit is continuous, the day of the event is not counted, and a limit that ends
  on a day when the act cannot be done moves to the next working day (`fimPrazo`). Which days are closed (weekends,
  holidays, tolerância de ponto, the office closed) is an input `closed : Date → Bool`; `fuel155` bounds the search
  for the next open day (31 days, a modelling choice). Every other article in the batch with "N dias" uses
  `fimPrazo`/`emTempo`/`findo`.
* Where the statute gives a duration but not the event that starts it, the starting date is an input (`inicio`) and the
  docstring says so (117-L n.º 2 and 131 n.º 5 and 130 n.º 6).
* "2 meses" (137 n.º 2) is counted from the same day of the month, clamped to the end of a shorter month (`addMonths`);
  the statute does not say how a month is counted.
* Persons and bodies that may appeal are small enumerations; judgments (relevance of a legal question, "interesses de
  particular relevância social", contradiction between decisions) are `Bool` fields of `FundamentosSTJ`.
* Money in the annex is in whole escudos (`1200$00` is `1200`). The annex is the 1984 text and the DB still shows it in
  force; it is formalized as written.

## Readings
* STJ appeals (117-L n.º 3, 132-A n.º 3, 147 n.º 5): the three alíneas are alternatives, added to "os casos em que é
  sempre admissível recurso". In c) the exception "salvo se tiver sido proferido acórdão de uniformização de
  jurisprudência com ele conforme" removes only the contradiction ground (`stj_c_sem_uniformizacao`).
* 117-J n.º 2: with several interessados, "findo o prazo" is counted from the last notification (`ultimaNotificacao`).
* 130 n.º 2: "em número não superior a três" is read as three witnesses per party that presents them.
* 144 n.º 4: "no próprio dia" is the day of the decision that grants the appeal.
* 151 n.os 9 and 10: the person who is exempt from prior payment under n.º 4 is not notified; the preparo is
  "insuficiente" when it is below the final account.
* Anexo art. 2 n.º 2: the table is read as a marginal (progressive) scale over the units of 1000$00 or fraction:
  each started thousand pays the rate of the band in which it falls (`variavelMarginal`). The other reading, a flat rate
  by the band of the total value applied to the whole value (`variavelPlana`), has a cliff at 200 000$00
  (`plana_penhasco`: 200 000$00 pays 2000$00 and 201 000$00 pays 1005$00) and so is not the one used. The bands
  "Até 200000" and "De 200000 a 1000000" share the value 200 000$00; it is put in the first (a).
* Anexo art. 9: "1 por mil" is rounded down to the escudo (the text does not say); the 5000$00 minimum applies below
  5 001 000$00.

## Findings
None. The different limits (10 days in 131 n.º 5 and 131-C n.º 3, 20 in 145 n.º 2, 30 in 141 n.º 1) belong to different
proceedings (rectification, qualification of a registration) and so do not conflict.

## Left out
* 117-J/127/129/130/138/142-A/144 steps that are only the passing of papers, hearing or competence (who decides,
  what the file contains) beyond the conditions and limits encoded.
* 129 n.º 3 and 7 (general rules of civil procedure, portaria), 130 n.º 3 and 4 (how the expert is named, powers),
  131-B n.º 3, 142-A n.º 4, 147-C n.º 5 and 6 (subsidiary law and court), 151 n.os 2, 3, 5 and 11 (who owes the
  emolumentos) except as noted in the docstrings.
-/

namespace Law.Acts.DL_224_1984.P002

open Law

/-! ## Counting time limits (art. 155) -/

/-- First open day at or after day number `d`, looking at most `f` days ahead. -/
def proxUtil (closed : Nat → Bool) : Nat → Nat → Nat
  | d, 0 => d
  | d, f + 1 => if closed d then proxUtil closed (d + 1) f else d

/-- How many days ahead the next open day is searched (modelling choice). -/
def fuel155 : Nat := 31

/-- Source: DL 224/1984 [decreto] art. 155 n.º 2 and n.º 3 (vigor 2013-09-01). End of a limit of `n` days from event
`ev`: continuous, the day of the event not counted, and moved to the first open day if it ends on a closed day. -/
def fimPrazo (closed : Date → Bool) (ev : Date) (n : Nat) : Date :=
  Date.ofDays (proxUtil (fun d => closed (Date.ofDays d)) (ev.toDays + n) fuel155)

/-- Source: DL 224/1984 [decreto] art. 155 n.º 1 (vigor 2013-09-01). "24 ou 48 horas" count as one or two days. -/
def horasEmDias : Nat → Option Nat
  | 24 => some 1
  | 48 => some 2
  | _ => none

/-- Source: DL 224/1984 [decreto] art. 155 n.º 2 and n.º 3 (vigor 2013-09-01). The act on `act` is in time. -/
def emTempo (closed : Date → Bool) (ev : Date) (n : Nat) (act : Date) : Bool :=
  decide (act ≤ fimPrazo closed ev n)

/-- Source: DL 224/1984 [decreto] art. 155 n.º 2 and n.º 3 (vigor 2013-09-01). The limit has ended before `hoje`. -/
def findo (closed : Date → Bool) (ev : Date) (n : Nat) (hoje : Date) : Bool :=
  decide (fimPrazo closed ev n < hoje)

theorem proxUtil_ge (closed : Nat → Bool) : ∀ (f d : Nat), d ≤ proxUtil closed d f
  | 0, d => Nat.le_refl d
  | f + 1, d => by
    simp only [proxUtil]
    split
    · have := proxUtil_ge closed f (d + 1)
      omega
    · exact Nat.le_refl d

/-- The end of a limit never falls on a closed day, provided one of the next `f` days is open. -/
theorem proxUtil_aberto (closed : Nat → Bool) :
    ∀ (f d k : Nat), k < f → closed (d + k) = false → closed (proxUtil closed d f) = false
  | 0, _, _, hk, _ => absurd hk (Nat.not_lt_zero _)
  | f + 1, d, k, hk, h => by
    simp only [proxUtil]
    by_cases hc : closed d = true
    · rw [if_pos hc]
      cases k with
      | zero =>
        have : closed d = false := h
        rw [this] at hc
        exact absurd hc (by simp)
      | succ k' =>
        exact proxUtil_aberto closed f (d + 1) k' (by omega)
          (by rw [show d + 1 + k' = d + (k' + 1) by omega]; exact h)
    · rw [if_neg hc]
      simpa using hc

/-- If the nominal end is an open day it is the end of the limit. -/
theorem proxUtil_igual (closed : Nat → Bool) (f d : Nat) (h : closed d = false) :
    proxUtil closed d (f + 1) = d := by
  simp [proxUtil, h]

/-- A limit of 5 days from Monday 2024-03-04 ends on Saturday 2024-03-09, so it moves to Monday 2024-03-11. -/
theorem exemplo_sabado :
    fimPrazo (fun t => decide (t.weekday ≥ 5)) ⟨2024, 3, 4⟩ 5 = ⟨2024, 3, 11⟩ := by decide +kernel

/-- A limit of 4 days from the same Monday ends on Friday and is not moved. -/
theorem exemplo_sexta :
    fimPrazo (fun t => decide (t.weekday ≥ 5)) ⟨2024, 3, 4⟩ 4 = ⟨2024, 3, 8⟩ := by decide +kernel

/-! ## Appeals to the Supremo Tribunal de Justiça (shared by 117-L, 132-A and 147) -/

/-- Grounds for a further appeal to the STJ. `sempreAdmissivel`: the case is one where an appeal is always admissible;
`a`: legal question clearly necessary for better application of the law; `b`: interests of particular social
relevance; `contradicao`: the acórdão contradicts another already final, same legislation, same fundamental question;
`uniformizadaConforme`: a uniformising acórdão conforming to the contradicting one exists. -/
structure FundamentosSTJ where
  sempreAdmissivel : Bool
  a : Bool
  b : Bool
  contradicao : Bool
  uniformizadaConforme : Bool

/-- Shared reading of the three STJ paragraphs: always-admissible cases, or a), or b), or c) without uniformisation. -/
def stjAdmissivel (s : FundamentosSTJ) : Bool :=
  s.sempreAdmissivel || s.a || s.b || (s.contradicao && !s.uniformizadaConforme)

/-- A contradiction is not enough when a uniformising acórdão conforms with the contradicting one. -/
theorem stj_c_sem_uniformizacao (s : FundamentosSTJ) (h1 : s.sempreAdmissivel = false) (h2 : s.a = false)
    (h3 : s.b = false) (h4 : s.uniformizadaConforme = true) : stjAdmissivel s = false := by
  simp [stjAdmissivel, h1, h2, h3, h4]

/-! ## Art. 117-J — decision of the appeal (Título VI, cap. I) -/

/-- Source: DL 224/1984 [decreto] art. 117-J n.º 1 (vigor 2002-01-01). Days to challenge the grounds of the appeal. -/
def prazoImpugnar117J : Nat := 10

inductive Passo117J
  | aguardar
  | vistaMinisterioPublico
  deriving DecidableEq, Repr

/-- Source: DL 224/1984 [decreto] art. 117-J n.º 1 and n.º 2 (vigor 2002-01-01). With no notification, or once the
10 days after the (last) notification have ended, the file goes to the Ministério Público; otherwise it waits. -/
def passo117J (closed : Date → Bool) (ultimaNotificacao : Option Date) (hoje : Date) : Passo117J :=
  match ultimaNotificacao with
  | none => .vistaMinisterioPublico
  | some d => if findo closed d prazoImpugnar117J hoje then .vistaMinisterioPublico else .aguardar

/-! ## Art. 117-L — appeal to the Relação (Título VI, cap. I) -/

inductive Parte117L
  | interessado
  | ministerioPublico
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 224/1984 [decreto] art. 117-L n.º 1 (vigor 2013-09-01). Who may appeal to the Relação. -/
def legitimo117L : Parte117L → Bool
  | .interessado => true
  | .ministerioPublico => true
  | .outro => false

/-- Source: DL 224/1984 [decreto] art. 117-L n.º 2 (vigor 2013-09-01). The appeal has suspensive effect. -/
def suspensivo117L : Bool := true

/-- Source: DL 224/1984 [decreto] art. 117-L n.º 2 (vigor 2013-09-01). The 30 days; the statute does not say what
starts them, so `inicio` is an input. -/
def prazoRelacao117L (closed : Date → Bool) (inicio apresentacao : Date) : Bool :=
  emTempo closed inicio 30 apresentacao

/-- Source: DL 224/1984 [decreto] art. 117-L n.º 3 (vigor 2013-09-01). Further appeal to the STJ. -/
def recursoSTJ117L (s : FundamentosSTJ) : Bool := stjAdmissivel s

/-! ## Art. 119 — suprimento in case of arresto, penhora or insolvency -/

inductive Declaracao119
  | naoPertence
  | nenhuma
  | pertence
  deriving DecidableEq, Repr

inductive Efeito119
  | conversaoOficiosa
  | meiosProcessuaisComuns
  deriving DecidableEq, Repr

/-- Source: DL 224/1984 [decreto] art. 119 n.º 1 (vigor 2008-07-21). The registered holder must be cited when there is a
provisional registration of arresto, penhora or insolvency over goods inscribed in favour of a person other than the
respondent, debtor or insolvent. -/
def precisaCitacao119 (registoProvisorioDeConstrangimento titularDiverso : Bool) : Bool :=
  registoProvisorioDeConstrangimento && titularDiverso

/-- Source: DL 224/1984 [decreto] art. 119 n.º 1 (vigor 2008-07-21). The cited holder has 10 days to declare. -/
def prazoDeclarar119 : Nat := 10

/-- Source: DL 224/1984 [decreto] art. 119 n.º 2 (vigor 2008-07-21). Edital notices stay up for 30 days at the junta de
freguesia of the property. -/
def prazoEditais119 : Nat := 30

/-- Source: DL 224/1984 [decreto] art. 119 n.º 2 (vigor 2008-07-21). The holder (or heirs) is cited by editais when absent
or dead. -/
def citacaoPorEditais119 (ausente falecido : Bool) : Bool := ausente || falecido

/-- Source: DL 224/1984 [decreto] art. 119 n.º 3 and n.º 4 (vigor 2008-07-21). No declaration, or a declaration that the
goods are not his, means communication for ex officio conversion; a declaration that they are his sends the parties to
the ordinary proceedings (and the fact and the notification date are noted in the register). -/
def efeito119 : Declaracao119 → Efeito119
  | .naoPertence => .conversaoOficiosa
  | .nenhuma => .conversaoOficiosa
  | .pertence => .meiosProcessuaisComuns

/-- Source: DL 224/1984 [decreto] art. 119 n.º 5 (vigor 2008-07-21). The provisional registration stays in force after its
normal end `fimNormal` if an action was registered while it was in force, until the action's registration is cancelled
(`cancelada`, the date of cancellation). -/
def provisorioVigente119 (fimNormal : Date) (accaoRegistadaEm : Option Date) (cancelada : Option Date)
    (hoje : Date) : Bool :=
  decide (hoje ≤ fimNormal) ||
    (match accaoRegistadaEm with
     | none => false
     | some r => decide (r ≤ fimNormal) &&
         (match cancelada with
          | none => true
          | some c => decide (hoje < c)))

/-- Source: DL 224/1984 [decreto] art. 119 n.º 6 (vigor 2008-07-21). If the action succeeds, the interested party must
ask for the conversion within 10 days of the decision becoming final. -/
def pedidoConversaoEmTempo119 (closed : Date → Bool) (transito pedido : Date) : Bool :=
  emTempo closed transito 10 pedido

/-- Once the action is registered in time the provisional registration outlives its normal end, unless cancelled. -/
theorem provisorio_prorrogado (fim r hoje : Date) (h : fim < hoje) (hr : r ≤ fim) :
    provisorioVigente119 fim (some r) none hoje = true := by
  have h1 : ¬ hoje ≤ fim := Nat.not_le.mpr h
  simp [provisorioVigente119, h1, hr]

/-! ## Art. 127 — liminar refusal (Título VI, cap. II) -/

/-- Source: DL 224/1984 [decreto] art. 127 n.º 1 (vigor 2008-07-21). The conservador rejects at once a request that is
manifestly unfounded (a judgment, input), by reasoned order notified to the applicant. -/
def indefereLiminarmente127 (manifestamenteImprocedente : Bool) : Bool := manifestamenteImprocedente

inductive Seguimento127
  | repara
  | notificaInteressadosERemete
  deriving DecidableEq, Repr

/-- Source: DL 224/1984 [decreto] art. 127 n.º 3 and n.º 4 (vigor 2008-07-21). After an appeal the conservador may repair
the decision, by reasoned order ordering the case to proceed; if not repaired, the interessados of art. 129 are
notified (10 days to challenge) and the file goes to the competent entity. -/
def seguimento127 (reparada : Bool) : Seguimento127 :=
  if reparada then .repara else .notificaInteressadosERemete

/-- Source: DL 224/1984 [decreto] art. 127 n.º 4 (vigor 2008-07-21). Days to challenge the grounds of the appeal. -/
def prazoImpugnar127 : Nat := 10

/-! ## Art. 129 — notification of interessados who are not applicants -/

/-- Source: DL 224/1984 [decreto] art. 129 n.º 1 (vigor 2008-07-21). Days to oppose the rectification. -/
def prazoOposicao129 : Nat := 10

/-- Source: DL 224/1984 [decreto] art. 129 n.º 1 (vigor 2008-07-21). Opposition is in time if lodged within 10 days of the
notification. -/
def oposicaoEmTempo129 (closed : Date → Bool) (notificacao oposicao : Date) : Bool :=
  emTempo closed notificacao prazoOposicao129 oposicao

inductive Notificado129
  | interessados
  | ministerioPublico
  deriving DecidableEq, Repr

/-- Source: DL 224/1984 [decreto] art. 129 n.º 2 (vigor 2008-07-21). If the interessados are uncertain the Ministério
Público is notified instead. -/
def notificado129 (interessadosIncertos : Bool) : Notificado129 :=
  if interessadosIncertos then .ministerioPublico else .interessados

/-- Source: DL 224/1984 [decreto] art. 129 n.º 6 (vigor 2008-07-21). Edital notices are posted for 30 days. -/
def prazoEditais129 : Nat := 30

/-- Source: DL 224/1984 [decreto] art. 129 n.º 6 and n.º 7 (vigor 2008-07-21). Places of posting: the registry office, the
junta de freguesia of the property and, when justified, the junta of the last known residence of the absent or dead
person; and also on an Internet site (n.º 7). Result: the number of mandatory places (registry office, junta, Internet site, plus the residence junta if justified). -/
def locaisEditais129 (justificaResidencia : Bool) : Nat :=
  3 + (if justificaResidencia then 1 else 0)

/-! ## Art. 130 — instruction and decision -/

/-- Source: DL 224/1984 [decreto] art. 130 n.º 2 (vigor 2008-07-21). At most three witnesses per party. -/
def testemunhasAdmitidas130 (porParte : Nat) : Bool := decide (porParte ≤ 3)

/-- Source: DL 224/1984 [decreto] art. 130 n.º 6 (vigor 2008-07-21). The decision on the rectification is given within 10
days; the statute gives no starting event, so `inicio` is an input. -/
def decisaoEmTempo130 (closed : Date → Bool) (inicio decisao : Date) : Bool :=
  emTempo closed inicio 10 decisao

/-- Source: DL 224/1984 [decreto] art. 130 n.º 1 (vigor 2008-07-21). Evidence is taken once the opposition is received or
its time has ended. -/
def iniciaProva130 (closed : Date → Bool) (oposicaoRecebida : Bool) (notificacao hoje : Date) : Bool :=
  oposicaoRecebida || findo closed notificacao prazoOposicao129 hoje

/-! ## Art. 131 — hierarchical appeal and judicial challenge (rectification) -/

/-- Source: DL 224/1984 [decreto] art. 131 n.º 5 (vigor 2013-09-01). Days to appeal or challenge, by a request that states
the grounds. -/
def prazoImpugnar131 : Nat := 10

/-- Source: DL 224/1984 [decreto] art. 131 n.º 5 (vigor 2013-09-01). Both routes have suspensive effect. -/
def suspensivo131 : Bool := true

/-- Source: DL 224/1984 [decreto] art. 131 n.º 4 (vigor 2013-09-01). Any interessado and the Ministério Público may appeal
or challenge. -/
def legitimo131 (interessado ministerioPublico : Bool) : Bool := interessado || ministerioPublico

/-- Source: DL 224/1984 [decreto] art. 131 n.º 2 (vigor 2013-09-01). Filing the judicial challenge precludes the right to
the hierarchical appeal (and, if already filed, amounts to withdrawing it). -/
def podeRecursoHierarquico131 (jaImpugnouJudicialmente : Bool) : Bool := !jaImpugnouJudicialmente

/-- Source: DL 224/1984 [decreto] art. 131 n.º 3 (vigor 2013-09-01). A hierarchical appeal already filed by another
interessado is suspended while a judicial challenge by someone else has not ended with a final decision. -/
def recursoHierarquicoSuspenso131 (outroImpugnouJudicialmente transitou : Bool) : Bool :=
  outroImpugnouJudicialmente && !transitou

/-- Source: DL 224/1984 [decreto] art. 131 n.º 5 and n.º 6 (vigor 2013-09-01). The appeal is made when the request is
presented at the registry office that gave the decision, and is in time if that is within 10 days of `inicio` (the
statute does not say what starts the period). A request presented elsewhere is not an interposition. -/
def interpostoEmTempo131 (closed : Date → Bool) (inicio apresentacao : Date) (noServicoDaDecisao : Bool) : Bool :=
  noServicoDaDecisao && emTempo closed inicio prazoImpugnar131 apresentacao

/-! ## Art. 131-A — subsequent procedure -/

/-- Source: DL 224/1984 [decreto] art. 131-A n.º 1 (vigor 2013-09-01). Days for interessados to challenge the grounds. -/
def prazoImpugnar131A : Nat := 10

/-- Source: DL 224/1984 [decreto] art. 131-A n.º 2 (vigor 2013-09-01). The file is sent to the competent entity when no
notification is needed or once the 10 days have ended. -/
def remete131A (closed : Date → Bool) (ultimaNotificacao : Option Date) (hoje : Date) : Bool :=
  match ultimaNotificacao with
  | none => true
  | some d => findo closed d prazoImpugnar131A hoje

/-! ## Art. 131-B — decision of the hierarchical appeal -/

/-- Source: DL 224/1984 [decreto] art. 131-B n.º 1 and n.º 2 (vigor 2013-09-01). Days to decide: 90; the advisory council,
when heard, has at most 60 days included in the 90. -/
def prazoDecisao131B : Nat := 90

def prazoConsultivo131B : Nat := 60

/-- Source: DL 224/1984 [decreto] art. 131-B n.º 1 and n.º 2 (vigor 2013-09-01). Latest day for the decision: hearing the
advisory council does not extend the 90 days. -/
def prazoMaximoDecisao131B (_ouveConsultivo : Bool) : Nat := prazoDecisao131B

/-- Hearing the council gives no extra time, and its 60 days fit inside the 90. -/
theorem consultivo_cabe_131B : prazoConsultivo131B ≤ prazoDecisao131B ∧
    ∀ b, prazoMaximoDecisao131B b = 90 := by
  refine ⟨by decide, fun _ => rfl⟩

/-! ## Art. 131-C — judicial challenge after the hierarchical appeal -/

inductive Resultado131C
  | improcedente
  | procedente
  deriving DecidableEq, Repr

/-- Source: DL 224/1984 [decreto] art. 131-C n.º 1 and n.º 2 (vigor 2013-09-01). After a dismissal the interessado may still
challenge in court; after the appeal succeeded, any other interessado may challenge, as to the part unfavourable to him
(`parteDesfavoravel`). -/
def podeImpugnarJudicialmente131C (r : Resultado131C) (eraRecorrente parteDesfavoravel : Bool) : Bool :=
  match r with
  | .improcedente => eraRecorrente
  | .procedente => !eraRecorrente && parteDesfavoravel

/-- Source: DL 224/1984 [decreto] art. 131-C n.º 3 (vigor 2013-09-01). The request is presented at the registry office
within 10 days of the notification of the decision. -/
def impugnacaoEmTempo131C (closed : Date → Bool) (notificacao apresentacao : Date) : Bool :=
  emTempo closed notificacao 10 apresentacao

/-- Source: DL 224/1984 [decreto] art. 131-C n.º 4 (vigor 2013-09-01). The file goes to the court within two days (of the
presentation of the request, the starting event being unstated). -/
def remessaTribunalEmTempo131C (closed : Date → Bool) (inicio remessa : Date) : Bool :=
  emTempo closed inicio 2 remessa

/-! ## Art. 132-A — appeal to the Relação -/

inductive Parte132A
  | interessado
  | conservador
  | ministerioPublico
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 224/1984 [decreto] art. 132-A n.º 1 (vigor 2013-09-01). Who may appeal to the Relação. -/
def legitimo132A : Parte132A → Bool
  | .outro => false
  | _ => true

/-- Source: DL 224/1984 [decreto] art. 132-A n.º 2 (vigor 2013-09-01). Suspensive effect; 30 days (the starting event is
unstated, so `inicio` is an input). -/
def recursoRelacaoEmTempo132A (closed : Date → Bool) (inicio apresentacao : Date) : Bool :=
  emTempo closed inicio 30 apresentacao

def suspensivo132A : Bool := true

/-- Source: DL 224/1984 [decreto] art. 132-A n.º 3 (vigor 2013-09-01). Further appeal to the STJ. -/
def recursoSTJ132A (s : FundamentosSTJ) : Bool := stjAdmissivel s

/-! ## Art. 137 — reform process -/

/-- Source: DL 224/1984 [decreto] art. 137 n.º 2 (vigor 2008-07-21) — "2 meses". Adds `n` months, keeping the day of the
month or the last day of a shorter month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let tot := t.y * 12 + (t.m - 1) + n
  let y := tot / 12
  let m := tot % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DL 224/1984 [decreto] art. 137 n.º 2 (vigor 2008-07-21). End of the edital period of 2 months, from `inicio`
(the statute does not say whether it runs from the first posting or the publication). -/
def fimEditais137 (inicio : Date) : Date := addMonths inicio 2

/-- Source: DL 224/1984 [decreto] art. 137 n.º 3 and n.º 4 (vigor 2008-07-21). The Ministério Público communicates to the
conservador once the edital period has ended and the citation was held valid by an order that became final; the end of
the period is then noted in the Diário and reconstitution follows. -/
def podeComunicar137 (inicio hoje : Date) (citacaoValidaTransitada : Bool) : Bool :=
  decide (fimEditais137 inicio < hoje) && citacaoValidaTransitada

example : fimEditais137 ⟨2024, 12, 31⟩ = ⟨2025, 2, 28⟩ := by decide

/-! ## Art. 138 — complaints -/

/-- Source: DL 224/1984 [decreto] art. 138 n.º 1 (vigor 2008-07-21). Days for complaints after the second edital citation. -/
def prazoReclamacao138 : Nat := 30

/-- Source: DL 224/1984 [decreto] art. 138 n.º 1 (vigor 2008-07-21). A complaint is in time if presented within 30 days of
the start of the period (the statute gives no event, so `inicio` is an input). -/
def reclamacaoEmTempo138 (closed : Date → Bool) (inicio apresentacao : Date) : Bool :=
  emTempo closed inicio prazoReclamacao138 apresentacao

inductive Fundamento138
  | omissaoDeInscricao
  | visaProprioRegisto
  deriving DecidableEq, Repr

inductive Tratamento138
  | inscricaoProvisoriaPorNatureza
  | juntaCopiasEAnotaPendencia
  deriving DecidableEq, Repr

/-- Source: DL 224/1984 [decreto] art. 138 n.º 2 and n.º 3 (vigor 2008-07-21). A complaint for omission of an inscription
leads to a provisional-by-nature inscription; one against the reformed register leads to copies being added to the file
and the pending complaint being noted. In both cases the complaints go to the competent court (n.º 4). -/
def tratamento138 : Fundamento138 → Tratamento138
  | .omissaoDeInscricao => .inscricaoProvisoriaPorNatureza
  | .visaProprioRegisto => .juntaCopiasEAnotaPendencia

/-! ## Art. 141 — limits and standing (registration qualification) -/

/-- Source: DL 224/1984 [decreto] art. 141 n.º 1 (vigor 2013-09-01). 30 days from the notification of art. 71. -/
def prazoRecurso141 : Nat := 30

/-- Source: DL 224/1984 [decreto] art. 141 n.º 1 (vigor 2013-09-01). The appeal or challenge is in time. -/
def recursoEmTempo141 (closed : Date → Bool) (notificacao apresentacao : Date) : Bool :=
  emTempo closed notificacao prazoRecurso141 apresentacao

/-- Source: DL 224/1984 [decreto] art. 141 n.º 3 (vigor 2013-09-01). A judicial challenge precludes the hierarchical
appeal and, if already filed, amounts to its withdrawal. -/
def podeRecursoHierarquico141 (jaImpugnouJudicialmente : Bool) : Bool := !jaImpugnouJudicialmente

/-- Source: DL 224/1984 [decreto] art. 141 n.º 4 (vigor 2013-09-01). Standing: the person who presented the registration
or the person he represented. -/
def legitimo141 (apresentante representado : Bool) : Bool := apresentante || representado

/-! ## Art. 142-A — subsequent procedure -/

/-- Source: DL 224/1984 [decreto] art. 142-A n.º 1 (vigor 2008-07-21). Days for the conservador to sustain or repair. -/
def prazoSustentar142A : Nat := 10

/-- Source: DL 224/1984 [decreto] art. 142-A n.º 3 (vigor 2008-07-21). Days to send the file when the decision is
sustained. -/
def prazoRemessa142A : Nat := 5

/-- Source: DL 224/1984 [decreto] art. 142-A n.º 1 (vigor 2008-07-21). The conservador's order is in time, whatever the
rank of the person who issued the contested order. -/
def sustentacaoEmTempo142A (closed : Date → Bool) (impugnacao despacho : Date) : Bool :=
  emTempo closed impugnacao prazoSustentar142A despacho

/-- Source: DL 224/1984 [decreto] art. 142-A n.º 3 (vigor 2008-07-21). The file is sent within 5 days if the decision is
sustained (nothing is sent if repaired). -/
def remessaEmTempo142A (closed : Date → Bool) (sustentada : Bool) (despacho remessa : Date) : Bool :=
  !sustentada || emTempo closed despacho prazoRemessa142A remessa

/-- Source: DL 224/1984 [decreto] art. 142-A n.º 2 (vigor 2008-07-21). The notification comes with copies of the
documents in the file: the notification is complete only then. -/
def notificacaoCompleta142A (comCopias : Bool) : Bool := comCopias

/-! ## Art. 144 — decision of the hierarchical appeal -/

/-- Source: DL 224/1984 [decreto] art. 144 n.º 1 and n.º 2 (vigor 2008-07-21). Decision in 90 days, by the president of
the IRN, who may hear the conselho técnico (at most 60 days, included in the 90). -/
def prazoDecisao144 : Nat := 90

def prazoTecnico144 : Nat := 60

/-- Source: DL 224/1984 [decreto] art. 144 n.º 1 and n.º 2 (vigor 2008-07-21). Latest day: hearing does not extend it. -/
def prazoMaximoDecisao144 (_ouveConselhoTecnico : Bool) : Nat := prazoDecisao144

/-- Source: DL 224/1984 [decreto] art. 144 n.º 4 (vigor 2008-07-21). If the appeal is granted, it is complied with on the
day of the decision. -/
def cumprimentoEmTempo144 (deferido : Bool) (decisao cumprimento : Date) : Bool :=
  !deferido || decide (cumprimento = decisao)

/-! ## Art. 145 — judicial challenge -/

/-- Source: DL 224/1984 [decreto] art. 145 n.º 1 and n.º 2 (vigor 2013-09-01). Only after the hierarchical appeal was
dismissed; the request is presented at the registry office within 20 days of the notification of the dismissal. -/
def impugnacaoEmTempo145 (closed : Date → Bool) (recursoImprocedente : Bool) (notificacao apresentacao : Date) : Bool :=
  recursoImprocedente && emTempo closed notificacao 20 apresentacao

/-- Source: DL 224/1984 [decreto] art. 145 n.º 3 (vigor 2013-09-01). The file goes to the court within 5 days, with the
file of the hierarchical appeal (the starting event is unstated). -/
def remessaTribunalEmTempo145 (closed : Date → Bool) (inicio remessa : Date) : Bool :=
  emTempo closed inicio 5 remessa

/-! ## Art. 147 — appeal against the judgment -/

inductive Parte147
  | impugnante
  | conservadorQueSustenta
  | presidenteIRN
  | ministerioPublico
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 224/1984 [decreto] art. 147 n.º 1 (vigor 2013-09-01). Who may always appeal to the Relação (suspensive
effect). -/
def legitimo147 : Parte147 → Bool
  | .outro => false
  | _ => true

def suspensivo147 : Bool := true

/-- Source: DL 224/1984 [decreto] art. 147 n.º 3 (vigor 2013-09-01). 30 days from the notification. -/
def recursoEmTempo147 (closed : Date → Bool) (notificacao apresentacao : Date) : Bool :=
  emTempo closed notificacao 30 apresentacao

/-- Source: DL 224/1984 [decreto] art. 147 n.º 4 (vigor 2013-09-01). The judgment is always notified to the president of
the IRN: the list of people who must be notified includes him whatever else. -/
def notificados147 (outros : List Parte147) : List Parte147 := Parte147.presidenteIRN :: outros

/-- Source: DL 224/1984 [decreto] art. 147 n.º 5 (vigor 2013-09-01). Further appeal to the STJ. -/
def recursoSTJ147 (s : FundamentosSTJ) : Bool := stjAdmissivel s

/-- Source: DL 224/1984 [decreto] art. 147 n.º 6 (vigor 2013-09-01). The registry is told of the decision after it becomes
final. -/
def comunicaDecisao147 (transitou : Bool) : Bool := transitou

/-- Source: DL 224/1984 [decreto] art. 147 n.º 7 (vigor 2013-09-01). The secretaria also tells the registry of the
withdrawal or desertion of the instance, and that the case was stopped more than 30 days through the challenger's
inertia. -/
def comunicaOutros147 (desistenciaOuDesercao : Bool) (diasParado : Nat) : Bool :=
  desistenciaOuDesercao || decide (30 < diasParado)

/-! ## Art. 147-C — refusal to issue certidões -/

/-- Source: DL 224/1984 [decreto] art. 147-C n.º 3 (vigor 2013-09-01). Reduced limits for the hierarchical appeal against
refusal of a certidão: 142-A n.º 1 from 10 to 5 days, 142-A n.º 3 from 5 to 2 days and 144 n.º 1 from 90 to 30 days. -/
def prazoSustentar147C : Nat := 5

def prazoRemessa147C : Nat := 2

def prazoDecisao147C : Nat := 30

/-- Source: DL 224/1984 [decreto] art. 147-C n.º 2 and n.º 4 (vigor 2013-09-01). The 30 days of art. 141 n.º 1 apply,
counted from the communication of the refusal. -/
def recursoEmTempo147C (closed : Date → Bool) (comunicacaoRecusa apresentacao : Date) : Bool :=
  emTempo closed comunicacaoRecusa prazoRecurso141 apresentacao

inductive Via147C
  | hierarquico
  | judicial
  deriving DecidableEq, Repr

inductive Foro147C
  | entidadeHierarquica
  | tribunalAdministrativo
  deriving DecidableEq, Repr

/-- Source: DL 224/1984 [decreto] art. 147-C n.º 1 and n.º 6 (vigor 2013-09-01). The interessado may use either route; the
judicial challenge goes to the administrative court of the area of the conservatória. -/
def foro147C : Via147C → Foro147C
  | .hierarquico => .entidadeHierarquica
  | .judicial => .tribunalAdministrativo

/-- The certidão limits are strictly shorter than the ordinary ones. -/
theorem prazos_certidao_menores :
    prazoSustentar147C < prazoSustentar142A ∧ prazoRemessa147C < prazoRemessa142A ∧
      prazoDecisao147C < prazoDecisao144 := by decide

/-- With the certidão limits, the whole path (sustain, send, decide) fits in 37 days; with the ordinary ones the
sustain-and-send steps alone take 15 days before the 90 days of decision. -/
theorem soma_certidao :
    prazoSustentar147C + prazoRemessa147C + prazoDecisao147C = 37 ∧
      prazoSustentar142A + prazoRemessa142A = 15 := by decide

/-! ## Art. 148 — effects of the challenge -/

inductive Facto148
  | improcedencia
  | desistencia
  | desercao
  | paragemPorInercia
  deriving DecidableEq, Repr

/-- Source: DL 224/1984 [decreto] art. 148 n.º 2 and n.º 3 (vigor 2013-09-01). The expiry period of the provisional
registration is suspended from the filing of the appeal or action until one of the facts of n.º 2 (dismissal,
withdrawal, desertion, or stoppage for more than 30 days through the appellant's inertia) is noted. -/
def caducidadeSuspensa148 (interposto : Bool) (factosAnotados : List Facto148) : Bool :=
  interposto && factosAnotados.isEmpty

/-- Source: DL 224/1984 [decreto] art. 148 n.º 2 (vigor 2013-09-01). A stoppage counts only after more than 30 days. -/
def paragemRelevante148 (diasParado : Nat) : Bool := decide (30 < diasParado)

inductive Situacao148
  | recusado
  | provisorio
  deriving DecidableEq, Repr

inductive Acto148
  | lavrarRegistoRecusado
  | converterOficiosamente
  deriving DecidableEq, Repr

/-- Source: DL 224/1984 [decreto] art. 148 n.º 4 (vigor 2013-09-01). On a final decision that the refusal is unfounded, the
conservador makes the refused registration (on the original presentation) or converts the provisional one. -/
def acto148 : Situacao148 → Acto148
  | .recusado => .lavrarRegistoRecusado
  | .provisorio => .converterOficiosamente

/-- Source: DL 224/1984 [decreto] art. 148 n.º 5 (vigor 2013-09-01). Where the qualification fails for breach of art. 73 or
omission of essential formalities, the conservador notes the success of the challenge and voids the note of refusal or the
provisional registration, marking a pending qualification. -/
def inutilizaAnotacao148 (inobservancia73 preteriuFormalidadesEssenciais : Bool) : Bool :=
  inobservancia73 || preteriuFormalidadesEssenciais

/-! ## Art. 151 — payment -/

inductive Apresentante151
  | tribunalComunicacao
  | ministerioPublicoApreensao
  | entidadeTitulacao
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 224/1984 [decreto] art. 151 n.º 4 (vigor 2017-05-31). Courts (communication of actions and decisions) and the
Ministério Público (criminal seizures it authorised, ordered or validated) need not pay in advance; the amounts go into
costs. -/
def dispensadoPreparo151 : Apresentante151 → Bool
  | .tribunalComunicacao => true
  | .ministerioPublicoApreensao => true
  | _ => false

/-- Source: DL 224/1984 [decreto] art. 151 n.º 5 (vigor 2017-05-31). Entities that execute deeds, authenticate private
documents or certify signatures must obtain from the person concerned, beforehand, the emolumentos and fees. -/
def deveObterPrevio151 : Apresentante151 → Bool
  | .entidadeTitulacao => true
  | _ => false

/-- Source: DL 224/1984 [decreto] art. 151 n.º 1 (vigor 2017-05-31). The preparo due at the request is the probable total
of the account (an input), unless exempt. -/
def preparoDevido151 (a : Apresentante151) (contaProvavel : Nat) : Nat :=
  if dispensadoPreparo151 a then 0 else contaProvavel

/-- Source: DL 224/1984 [decreto] art. 151 n.º 9 and n.º 10 (vigor 2017-05-31). The registry notifies the interessado to
pay, within two days, the missing amounts when no preparo was made and the request was not rejected under art. 66 n.º 3,
or the preparo proves insufficient (below the final account), or deficiencies were supplied under art. 73 n.º 8.
The persons exempt under n.º 4 are not notified. -/
def deveNotificar151 (a : Apresentante151) (preparoFeito rejeitado66n3 : Bool) (preparo contaFinal : Nat)
    (suprimento73n8 : Bool) : Bool :=
  !dispensadoPreparo151 a &&
    ((!preparoFeito && !rejeitado66n3) || (preparoFeito && decide (preparo < contaFinal)) || suprimento73n8)

/-- Source: DL 224/1984 [decreto] art. 151 n.º 9 (vigor 2017-05-31). Days to pay what is missing. -/
def prazoEntrega151 : Nat := 2

/-- Source: DL 224/1984 [decreto] art. 151 n.º 3 (vigor 2017-05-31). Whoever presents the registration or requests the act
delivers the amounts due, including the penalty for late registration. -/
def aEntregar151 (emolumentos taxas sancaoTardia : Nat) : Nat := emolumentos + taxas + sancaoTardia

/-- A request made with the exact preparo and not rejected does not trigger notification. -/
theorem sem_notificacao_se_suficiente (preparo conta : Nat) (h : conta ≤ preparo) :
    deveNotificar151 .outro true false preparo conta false = false := by
  have : ¬ preparo < conta := by omega
  simp [deveNotificar151, dispensadoPreparo151, this]

/-! ## Annex art. 2 — emolumento per inscription (1984, escudos) -/

/-- Source: DL 224/1984 [anexo] art. 2 n.º 1 (vigor 1984-08-31). Fixed emolumento per inscription, 1200$00. -/
def fixoInscricao : Nat := 1200

/-- Number of started thousands (1000$00 "ou fracção"). -/
def milhares (valor : Nat) : Nat := (valor + 999) / 1000

/-- Source: DL 224/1984 [anexo] art. 2 n.º 2 (vigor 1984-08-31). Variable part, marginal reading: each started thousand
pays 10$00 up to 200 000$00, 5$00 up to 1 000 000$00, 4$00 up to 10 000 000$00 and 3$00 on the excess. -/
def variavelMarginal (valor : Nat) : Nat :=
  let u := milhares valor
  if u ≤ 200 then 10 * u
  else if u ≤ 1000 then 2000 + 5 * (u - 200)
  else if u ≤ 10000 then 6000 + 4 * (u - 1000)
  else 42000 + 3 * (u - 10000)

/-- Source: DL 224/1984 [anexo] art. 2 n.º 2 (vigor 1984-08-31). The other reading: the rate of the band of the total
value applies to the whole value (rejected; kept to show the cliff). -/
def variavelPlana (valor : Nat) : Nat :=
  let u := milhares valor
  if u ≤ 200 then 10 * u
  else if u ≤ 1000 then 5 * u
  else if u ≤ 10000 then 4 * u
  else 3 * u

/-- Source: DL 224/1984 [anexo] art. 2 n.º 2 and n.º 3 (vigor 1984-08-31). The variable emolumento is due only for an
inscription of determined value above 100 000$00, and not for acquisition inscriptions prior to that of the applicant
(n.º 3). -/
def devidoVariavel (valorDeterminado : Option Nat) (aquisicaoAnterior : Bool) : Bool :=
  match valorDeterminado with
  | none => false
  | some v => decide (100000 < v) && !aquisicaoAnterior

/-- Source: DL 224/1984 [anexo] art. 2 n.º 1, n.º 2 and n.º 3 (vigor 1984-08-31). Total emolumento of an inscription,
in escudos. -/
def emolumentoInscricao (valorDeterminado : Option Nat) (aquisicaoAnterior : Bool) : Nat :=
  fixoInscricao +
    (match valorDeterminado with
     | none => 0
     | some v => if devidoVariavel valorDeterminado aquisicaoAnterior then variavelMarginal v else 0)

/-- The marginal reading never charges less for a higher value. -/
theorem variavelMarginal_mono (v w : Nat) (h : v ≤ w) : variavelMarginal v ≤ variavelMarginal w := by
  simp only [variavelMarginal, milhares]
  repeat' split
  all_goals omega

/-- The flat reading is not monotone: 200 000$00 pays 2000$00 but 201 000$00 pays 1005$00. -/
theorem plana_penhasco : variavelPlana 200000 = 2000 ∧ variavelPlana 201000 = 1005 := by decide

/-- The two readings agree up to 200 000$00 and differ above it. -/
theorem leituras_diferem :
    (∀ v, v ≤ 200000 → variavelPlana v = variavelMarginal v) ∧ variavelPlana 201000 ≠ variavelMarginal 201000 := by
  refine ⟨fun v hv => ?_, by decide⟩
  simp only [variavelPlana, variavelMarginal, milhares]
  repeat' split
  all_goals omega

/-- An inscription of exactly 100 000$00 pays only the fixed part. -/
theorem cem_mil_so_fixo : emolumentoInscricao (some 100000) false = 1200 := by decide

/-- A prior acquisition inscription pays only the fixed part, whatever the value. -/
theorem aquisicao_anterior_so_fixo (v : Nat) : emolumentoInscricao (some v) true = 1200 := by
  simp [emolumentoInscricao, devidoVariavel, fixoInscricao]

/-! ## Annex art. 9 — urgency -/

/-- Source: DL 224/1984 [anexo] art. 9 (vigor 1984-09-29). Emolumento for urgent registration: 1 per mil of the value of
the registered fact (rounded down to the escudo, the text does not say), with a minimum of 5000$00. -/
def urgencia (valor : Nat) : Nat := max 5000 (valor / 1000)

/-- The minimum applies exactly below 5 001 000$00 and the charge is never below 5000$00. -/
theorem urgencia_minimo (v : Nat) : 5000 ≤ urgencia v ∧ (v < 5001000 → urgencia v = 5000) := by
  simp only [urgencia]
  constructor
  · omega
  · intro h; omega

theorem urgencia_mono (v w : Nat) (h : v ≤ w) : urgencia v ≤ urgencia w := by
  simp only [urgencia]; omega

end Law.Acts.DL_224_1984.P002
