--*************************************************************
--****** オブジェクト : ビュー [toho].[VK_会計連携支払データ]
--****** 更新履歴 　　: Rev 11.11.10 新規作成 鈴木
--****** 更新履歴     : Rev 12.5.23  自社仕入先CDについて、ISNULL処理・NULLIF処理追加 吉村
--*************************************************************
if exists (select * from sysobjects where id = object_id('VK_会計連携支払データ') and sysstat & 0xf = 2)
	drop view VK_会計連携支払データ
GO

CREATE VIEW VK_会計連携支払データ

AS

SELECT K_支払伝票HF.企業CD
     , K_支払伝票HF.伝票番号
     , K_支払伝票HF.仕入先CD
     , M_企業仕入先.仕入先略称
     , ISNULL(NULLIF(M_企業仕入先.自社仕入先CD, ''), K_支払伝票HF.仕入先CD) AS 自社仕入先CD
     , K_支払伝票HF.支払日
     , K_支払伝票MF.行番号
     , K_支払伝票MF.支払方法
     , K_支払伝票MF.支払金額
  FROM K_支払伝票HF
  LEFT JOIN
       K_支払伝票MF
    ON K_支払伝票HF.企業CD = K_支払伝票MF.企業CD
   AND K_支払伝票HF.伝票番号 = K_支払伝票MF.伝票番号
  LEFT JOIN
       M_企業仕入先
    ON K_支払伝票HF.企業CD = M_企業仕入先.企業CD
   AND K_支払伝票HF.仕入先CD = M_企業仕入先.仕入先CD

GO

