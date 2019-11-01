--*************************************************************
--****** オブジェクト : View [VA_日別時間売上DL_曜日]
--****** 更新履歴 　　: 2011/12/08 新規作成 By 酒匂
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VA_日別時間売上DL_曜日') and sysstat & 0xf = 2)
	drop view VA_日別時間売上DL_曜日
GO

CREATE VIEW VA_日別時間売上DL_曜日

AS

SELECT A_日別時間売上F.企業CD
      ,A_日別時間売上F.店舗CD
      ,A_日別時間売上F.売上日
      ,A_日別売上F.曜日区分
      ,CASE  A_日別売上F.曜日区分
			WHEN 1 THEN  '日'
			WHEN 2 THEN  '月'
			WHEN 3 THEN  '火'
			WHEN 4 THEN  '水'
			WHEN 5 THEN  '木'
			WHEN 6 THEN  '金'
			WHEN 7 THEN  '土'
	   END AS 曜日
      ,時間
      ,分
      ,O組数
      ,O客数
      ,O金額
      ,S組数
      ,S客数
      ,S金額
      ,A_日別時間売上F.ﾕｰｻﾞID
      ,A_日別時間売上F.更新日付
  FROM A_日別時間売上F
  LEFT JOIN A_日別売上F
	  ON  A_日別時間売上F.企業CD = A_日別売上F.企業CD
	  AND A_日別時間売上F.店舗CD = A_日別売上F.店舗CD
	  AND A_日別時間売上F.売上日 = A_日別売上F.売上日


GO







 