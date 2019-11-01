--*************************************************************
--****** オブジェクト : ビュー [dbo].[VM_企業食材業態使用可否]
--****** 備考         : 各種設定状況ダウンロード用
--****** 更新履歴     : Rev 16.8.4  新規作成 藤本
--*************************************************************
if exists (select * from sysobjects where id = object_id('VM_企業食材業態使用可否') and sysstat & 0xf = 2)
	drop view VM_企業食材業態使用可否
GO

CREATE VIEW VM_企業食材業態使用可否

AS

SELECT
  M_業態.企業CD AS 企業CD
  , M_企業.企業名称 AS 企業名
  , '[' + M_企業食材.企業食材CD + ']' AS 企業食材CD
  , M_企業食材.企業食材名称 AS 企業食材名
  , M_業態.業態CD AS 業態CD
  , M_業態.業態名称 AS 業態名
  , CASE 
    WHEN M_使用食材選択.企業食材CD IS NULL 
    THEN 1 
    ELSE 0 
    END AS 使用可否区分
  , REPLACE (CONVERT(varchar, GETDATE(), 20), '-', '/') AS 出力日時
FROM
  M_業態 WITH(NOLOCK)
  INNER JOIN M_企業  WITH(NOLOCK)
    ON M_企業.企業CD = M_業態.企業CD 
  INNER JOIN M_企業食材  WITH(NOLOCK)
    ON M_企業.企業CD = M_企業食材.企業CD 
  LEFT JOIN M_使用食材選択  WITH(NOLOCK)
    ON M_使用食材選択.企業CD = M_企業食材.企業CD 
    AND M_使用食材選択.企業食材CD = M_企業食材.企業食材CD 
    AND M_使用食材選択.KeyCD = M_業態.業態CD 
    AND M_使用食材選択.区分 = 0

GO
