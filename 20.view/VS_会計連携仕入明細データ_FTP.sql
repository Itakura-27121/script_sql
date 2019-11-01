--*************************************************************
--****** オブジェクト : ビュー [toho].[VS_会計連携仕入明細データ_FTP]
--****** 更新履歴     : Rev 12.04.26 新規作成 吉村
--*************************************************************
if exists (select * from sysobjects where id = object_id('VS_会計連携仕入明細データ_FTP') and sysstat & 0xf = 2)
	drop view VS_会計連携仕入明細データ_FTP
GO

CREATE VIEW VS_会計連携仕入明細データ_FTP

AS


SELECT S_仕入伝票HF.企業伝票番号
     , S_仕入伝票HF.企業CD
     , S_仕入伝票HF.店舗CD
     , S_仕入伝票HF.部門CD
     , S_仕入伝票HF.伝票区分
     , S_仕入伝票HF.支払区分
     , S_仕入伝票HF.発注日
     , S_仕入伝票HF.仕入日
     , S_仕入伝票HF.精算仕入日
     , REPLACE(S_仕入伝票HF.発注日,'/','') AS 発注日YYYYMMDD
     , REPLACE(S_仕入伝票HF.仕入日,'/','') AS 仕入日YYYYMMDD
     , REPLACE(S_仕入伝票HF.精算仕入日,'/','') AS 精算仕入日YYYYMMDD
     , S_仕入伝票HF.仕入先CD
     , S_仕入伝票HF.仕入先営業所CD
     , S_仕入伝票HF.科目CD
     , CASE WHEN S_仕入伝票HF.伝票区分 = 1 THEN '-' ELSE ' ' END AS 店舗伝票合計金額符号
     , S_仕入伝票HF.店舗伝票合計金額
     , CASE WHEN S_仕入伝票HF.伝票区分 = 1 THEN '-' ELSE ' ' END AS 店舗伝票外税対象金額符号
     , S_仕入伝票HF.店舗伝票外税対象金額
     , CASE WHEN S_仕入伝票HF.伝票区分 = 1 THEN '-' ELSE ' ' END AS 店舗伝票外税消費税金額符号
     , S_仕入伝票HF.店舗伝票外税消費税金額
     , CASE WHEN S_仕入伝票HF.伝票区分 = 1 THEN '-' ELSE ' ' END AS 伝票合計金額符号
     , S_仕入伝票HF.伝票合計金額
     , CASE WHEN S_仕入伝票HF.伝票区分 = 1 THEN '-' ELSE ' ' END AS 伝票外税対象金額符号
     , S_仕入伝票HF.伝票外税対象金額
     , CASE WHEN S_仕入伝票HF.伝票区分 = 1 THEN '-' ELSE ' ' END AS 伝票外税消費税金額符号
     , S_仕入伝票HF.伝票外税消費税金額
     , S_仕入伝票HF.備考
     , S_仕入伝票MF.行番号
     , S_仕入伝票MF.企業食材CD
     , S_仕入伝票MF.業者食材CD
     , CASE WHEN S_仕入伝票HF.伝票区分 = 1 THEN '-' ELSE ' ' END AS 数量符号
     , S_仕入伝票MF.仕入数量
     , ABS(S_仕入伝票MF.店舗仕入単価) AS 店舗仕入単価
     , CASE WHEN S_仕入伝票HF.伝票区分 = 1 THEN '-' ELSE ' ' END AS 店舗仕入金額符号
     , ABS(S_仕入伝票MF.店舗仕入金額) AS 店舗仕入金額
     , ABS(S_仕入伝票MF.仕入単価) AS 仕入単価
     , CASE WHEN S_仕入伝票HF.伝票区分 = 1 THEN '-' ELSE ' ' END AS 仕入金額符号
     , ABS(S_仕入伝票MF.仕入金額) AS 仕入金額
  FROM S_仕入伝票HF
  LEFT JOIN
       S_仕入伝票MF
    ON S_仕入伝票HF.企業CD = S_仕入伝票MF.企業CD
   AND S_仕入伝票HF.企業伝票番号 = S_仕入伝票MF.企業伝票番号

GO

