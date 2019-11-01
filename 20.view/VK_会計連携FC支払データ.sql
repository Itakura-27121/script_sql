--*************************************************************
--****** オブジェクト : ビュー [toho].[VK_会計連携FC支払データ]
--****** 更新履歴 　　: Rev 11.11.10 新規作成 鈴木
--****** 更新履歴     : Rev 12.5.23  自社仕入先CDについて、ISNULL処理・NULLIF処理追加 吉村
--*************************************************************
if exists (select * from sysobjects where id = object_id('VK_会計連携FC支払データ') and sysstat & 0xf = 2)
	drop view VK_会計連携FC支払データ
GO

CREATE VIEW VK_会計連携FC支払データ

AS

SELECT K_FC支払伝票HF.企業CD
     , K_FC支払伝票HF.伝票番号
     , K_FC支払伝票HF.FC親企業CD FC企業CD
     , K_FC支払伝票HF.仕入先CD
     , M_企業仕入先.仕入先略称
     , ISNULL(NULLIF(M_企業仕入先.自社仕入先CD, ''), K_FC支払伝票HF.仕入先CD) AS 自社仕入先CD
     , K_FC支払伝票HF.支払日
     , K_FC支払伝票MF.行番号
     , K_FC支払伝票MF.支払方法
     , K_FC支払伝票MF.支払金額
  FROM K_FC支払伝票HF
  LEFT JOIN
       K_FC支払伝票MF
    ON K_FC支払伝票HF.企業CD = K_FC支払伝票MF.企業CD
   AND K_FC支払伝票HF.伝票番号 = K_FC支払伝票MF.伝票番号
   AND K_FC支払伝票HF.FC親企業CD = K_FC支払伝票MF.FC親企業CD
  LEFT JOIN
       M_企業仕入先
    ON K_FC支払伝票HF.FC親企業CD = M_企業仕入先.企業CD
   AND K_FC支払伝票HF.仕入先CD = M_企業仕入先.仕入先CD

GO

