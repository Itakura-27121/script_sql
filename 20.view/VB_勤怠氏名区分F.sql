/*ΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣ
//  関数名		: VB_勤怠氏名区分F					 
//  版数		: 001								 
//  機能概要	: ダウンロード用（氏名、区分付）			 			 
//  更新履歴	: 2009/08/24 Ver 9.8.24 新規作成 BY 山村
//  更新履歴	: 2011/06/17 Ver 11.6.17 新勤怠項目追加による不具合対応 by M.Iiduka
//ΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣ*/
if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VB_勤怠氏名区分F]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VB_勤怠氏名区分F]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO


CREATE    VIEW VB_勤怠氏名区分F

AS

SELECT 
	B_勤怠F.企業CD ,
	B_勤怠F.社員CD ,
	氏名,
	社員区分,
	年月日 ,
	B_勤怠F.店舗CD ,
	B_勤怠F.部署CD ,
	勤務区分	,
	打刻出勤時間 ,
	打刻退勤時間 ,
	打刻休憩1開始時間 ,
	打刻休憩1終了時間	,
	打刻休憩2開始時間	,
	打刻休憩2終了時間	,
	打刻休憩3開始時間	,
	打刻休憩3終了時間	,
	出勤時間 ,
	退勤時間 ,
	休憩1開始時間	,
	休憩1終了時間 ,
	休憩2開始時間	,
	休憩2終了時間	,
	休憩3開始時間	,
	休憩3終了時間	,
	実労働時間 ,
	単価1時間	,
	単価2時間	,
	単価3時間	,
	単価4時間	,
	休憩1時間	,
	休憩2時間 ,
	休憩3時間 ,
	残業時間 ,
	単価1残業時間 ,
	単価2残業時間 ,
	単価3残業時間 ,
	単価4残業時間 ,
	普通残業時間 ,
	深夜時間,
	深夜残業時間 ,
	休出残業時間 ,
	遅刻時間 ,
	早退時間 ,
	入力店舗CD ,
	応援ﾌﾗｸﾞ ,
	人件費 ,
	ｶｳﾝﾄ1 ,
	ｶｳﾝﾄ2 ,
	ｶｳﾝﾄ3 ,
	B_勤怠F.備考 AS 備考,
	B_勤怠F.ﾕｰｻﾞID ,
	B_勤怠F.更新日付 
	
FROM B_勤怠F
LEFT JOIN M_社員
  ON B_勤怠F.企業CD=M_社員.企業CD
 AND B_勤怠F.社員CD=M_社員.社員CD
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

