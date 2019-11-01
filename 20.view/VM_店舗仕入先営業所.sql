--*************************************************************
--****** オブジェクト : ビュー [dbo].[VM_店舗仕入先営業所]
--****** 備考         : 各種設定状況ダウンロード用
--****** 更新履歴     : Rev 16.8.4  新規作成 藤本
--*************************************************************
if exists (select * from sysobjects where id = object_id('VM_店舗仕入先営業所') and sysstat & 0xf = 2)
	drop view VM_店舗仕入先営業所
GO

CREATE VIEW VM_店舗仕入先営業所

AS

SELECT
  M_企業.企業CD AS 企業CD
  , M_企業.企業名称 AS 企業名
  , M_店舗.店舗CD AS 店舗CD
  , M_店舗.店舗名称 AS 店舗名
  , M_企業仕入先.仕入先CD AS 仕入先CD
  , M_企業仕入先.仕入先略称 AS 仕入先略称
  , ISNULL(M_仕入先営業所設定.営業所CD,0) AS 営業所CD
  , ISNULL(M_仕入先営業所.営業所名称,'') AS 営業所名
  , ISNULL(M_店舗仕入先選択.優先順位,99) AS 優先順位
  , ISNULL(M_店舗仕入先選択.自動検品区分,0) AS 自動検品区分
  , ISNULL(M_店舗仕入先選択.取引終了日,'9999/99/99') AS 仕入先取引終了日
  , REPLACE (CONVERT(varchar, GETDATE(), 20), '-', '/') AS 出力日時
FROM
  M_店舗 WITH (NOLOCK) 
  INNER JOIN M_企業修正 WITH (NOLOCK) 
    ON M_店舗.企業CD = M_企業修正.企業CD 
  LEFT JOIN M_店舗詳細 WITH (NOLOCK) 
    ON M_店舗詳細.企業CD = M_店舗.企業CD 
    AND M_店舗詳細.店舗CD = M_店舗.店舗CD 
  INNER JOIN M_企業 WITH (NOLOCK) 
    ON M_企業.企業CD = M_店舗.企業CD 
  INNER JOIN M_企業仕入先 WITH (NOLOCK) 
    ON M_企業仕入先.企業CD = M_店舗.企業CD 
  INNER JOIN M_店舗仕入先選択 WITH (NOLOCK) 
    ON M_店舗仕入先選択.企業CD = M_店舗.企業CD 
    AND M_店舗仕入先選択.店舗CD = M_店舗.店舗CD 
    AND M_店舗仕入先選択.仕入先CD = M_企業仕入先.仕入先CD
  LEFT JOIN M_仕入先営業所設定 WITH (NOLOCK) 
    ON M_仕入先営業所設定.企業CD = M_店舗仕入先選択.企業CD 
    AND M_仕入先営業所設定.店舗CD = M_店舗仕入先選択.店舗CD 
    AND M_仕入先営業所設定.仕入先CD = M_店舗仕入先選択.仕入先CD 
  LEFT JOIN M_仕入先営業所 WITH (NOLOCK) 
    ON M_仕入先営業所.仕入先CD = M_仕入先営業所設定.仕入先CD 
   AND M_仕入先営業所.営業所CD = M_仕入先営業所設定.営業所CD 
WHERE 
   ISNULL(M_店舗詳細.ASPITﾃﾞｰﾀ終了日付,'9999/99/99')
    >= CONVERT( VARCHAR, DATEADD(MONTH, M_企業修正.終了店舗表示期間 * - 1, GETDATE()), 111 ) 

GO
