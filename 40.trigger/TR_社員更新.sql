
/****** Object:  Trigger [dbo].[TR_社員更新]    Script Date: 2014/11/07 16:53:37 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

DROP  TRIGGER [dbo].[TR_社員更新]
GO

CREATE  TRIGGER [dbo].[TR_社員更新]
ON 	[dbo].[M_社員]
FOR INSERT,UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_社員更新
■	版数		:	001
■	機能概要	:	M_社員変更時の履歴保持対応(変更時のみ登録)
■	備考		:
■	更新履歴	: 	2011/05/10 	新規作成 by Nishino
■	更新履歴	: 	2011/09/06 	項目『管理区分2』『管理区分3』追加 by Nishino
■	更新履歴	: 	2011/12/06 	項目『評価』『交通費上限』追加 by M.Iiduka
■	更新履歴	: 	2012/02/09 	項目『ﾀｲﾑﾚｺｰﾀﾞｰﾊﾟｽﾜｰﾄﾞ』追加 by M.Iiduka
■	更新履歴	: 	2012/04/11 	Z_従業員情報更新管理の更新処理追加 by 神田
■	更新履歴	: 	2012/06/01 	Z_従業員情報更新管理の更新にNULL判定追加などもろもろ修正 by 吉村
■	更新履歴	: 	2012/06/06 	開始時の「SET NOCOUNT ON」終了時の「SET NOCOUNT OFF」を追加。 by 吉村
■	更新履歴	: 	2014/10/29 	ｼﾌﾄﾊﾟﾀｰﾝCD、休憩時間3まで追加 by 樋野
■	更新履歴	: 	2018/08/24 	No.17_001 勤怠大改修PJ_1次（s-682） by 吉村み
■	更新履歴	: 	2025/02/10 	V2A9-1198 エラー情報検知(タイムレコーダータイムアウト検知)改善対応（help-13278）by tamura
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
SET NOCOUNT ON

DECLARE @varSysDate		varchar(10)		/* ｼｽﾃﾑ日付[yyyy/mm/dd] */
DECLARE @varSysDateFull	varchar(19)		/* ｼｽﾃﾑ日付[yyyy/mm/dd hh:MM:ss] */
/* M_社員の情報 */
DECLARE @Kigyo int
DECLARE @Shain int
DECLARE @Tenpo int
DECLARE @UserID			varchar(8)
DECLARE @UpdateDate		varchar(19)
/* Z_従業員情報更新管理の変数 */
DECLARE @OuenTenpoCd int	/* 応援先CD */
DECLARE @DataExist int		/* データ存在チェック */
DECLARE @InsCnt int		/* 登録件数 */
DECLARE @DelCnt int		/* 削除件数 */
	
	SET @InsCnt = 0
	SET @DelCnt = 0
	SELECT @InsCnt = ISNULL(COUNT(*), 0) FROM INSERTED
	SELECT @DelCnt = ISNULL(COUNT(*), 0) FROM DELETED

	SET @varSysDate = LEFT(REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),10)	/* ｼｽﾃﾑ日付[yyyy/mm/dd]取得 */
	SET @varSysDateFull = REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')	/* ｼｽﾃﾑ日付[yyyy/mm/dd]取得 */
		

	/* DELETEDテーブルとINSERTEDテーブルを比較 */
	SET @Kigyo = Null

		SELECT
			@Kigyo = DELETED.企業CD
			,@Shain = DELETED.社員CD
			,@Tenpo = CASE WHEN INSERTED.新店舗開始日 > @varSysDate THEN INSERTED.店舗CD ELSE INSERTED.新店舗CD END
			,@UserID = INSERTED.ﾕｰｻﾞID
			,@UpdateDate = INSERTED.更新日付
		FROM   DELETED LEFT JOIN INSERTED
		ON     DELETED.企業CD = INSERTED.企業CD
		AND    DELETED.社員CD = INSERTED.社員CD
		WHERE
			   DELETED.社員区分               <> INSERTED.社員区分
			OR DELETED.ID番号                 <> INSERTED.ID番号
			OR DELETED.氏名                   <> INSERTED.氏名                   
			OR DELETED.ｶﾅ氏名                 <> INSERTED.ｶﾅ氏名                 
			OR DELETED.性別                   <> INSERTED.性別                   
			OR DELETED.既婚情報               <> INSERTED.既婚情報               
			OR DELETED.控除                   <> INSERTED.控除                   
			OR DELETED.応援区分               <> INSERTED.応援区分               
			OR DELETED.ｼﾌﾄ用ﾗﾝｸ               <> INSERTED.ｼﾌﾄ用ﾗﾝｸ               
			OR DELETED.出退勤管理区分         <> INSERTED.出退勤管理区分         
			OR DELETED.生年月日               <> INSERTED.生年月日               
			OR DELETED.郵便番号               <> INSERTED.郵便番号               
			OR DELETED.住所1                  <> INSERTED.住所1                  
			OR DELETED.住所2                  <> INSERTED.住所2                  
			OR DELETED.電話番号               <> INSERTED.電話番号               
			OR DELETED.携帯電話番号           <> INSERTED.携帯電話番号           
			OR DELETED.ﾒｰﾙｱﾄﾞﾚｽ               <> INSERTED.ﾒｰﾙｱﾄﾞﾚｽ               
			OR DELETED.入社年月日             <> INSERTED.入社年月日             
			OR DELETED.退社年月日             <> INSERTED.退社年月日             
			OR DELETED.新店舗開始日           <> INSERTED.新店舗開始日           
			OR DELETED.店舗CD                 <> INSERTED.店舗CD                 
			OR DELETED.部署CD                 <> INSERTED.部署CD                 
			OR DELETED.新店舗CD               <> INSERTED.新店舗CD               
			OR DELETED.新部署CD               <> INSERTED.新部署CD               
			OR DELETED.給与区分               <> INSERTED.給与区分               
			OR DELETED.新単価開始日           <> INSERTED.新単価開始日           
			OR DELETED.日給                   <> INSERTED.日給                   
			OR DELETED.基本単価               <> INSERTED.基本単価               
			OR DELETED.単価1                  <> INSERTED.単価1                  
			OR DELETED.単価2                  <> INSERTED.単価2                  
			OR DELETED.単価3                  <> INSERTED.単価3                  
			OR DELETED.単価4                  <> INSERTED.単価4                  
			OR DELETED.単価UP適用区分         <> INSERTED.単価UP適用区分         
			OR DELETED.新日給                 <> INSERTED.新日給                 
			OR DELETED.新基本単価             <> INSERTED.新基本単価             
			OR DELETED.新単価1                <> INSERTED.新単価1                
			OR DELETED.新単価2                <> INSERTED.新単価2                
			OR DELETED.新単価3                <> INSERTED.新単価3                
			OR DELETED.新単価4                <> INSERTED.新単価4                
			OR DELETED.新単価UP適用区分       <> INSERTED.新単価UP適用区分       
			OR DELETED.交通費区分             <> INSERTED.交通費区分             
			OR DELETED.交通費                 <> INSERTED.交通費                 
			OR DELETED.出勤区分0              <> INSERTED.出勤区分0              
			OR DELETED.出勤時間開始0          <> INSERTED.出勤時間開始0          
			OR DELETED.出勤時間終了0          <> INSERTED.出勤時間終了0          
			OR DELETED.出勤区分1              <> INSERTED.出勤区分1              
			OR DELETED.出勤時間開始1          <> INSERTED.出勤時間開始1          
			OR DELETED.出勤時間終了1          <> INSERTED.出勤時間終了1          
			OR DELETED.出勤区分2              <> INSERTED.出勤区分2              
			OR DELETED.出勤時間開始2          <> INSERTED.出勤時間開始2          
			OR DELETED.出勤時間終了2          <> INSERTED.出勤時間終了2          
			OR DELETED.出勤区分3              <> INSERTED.出勤区分3              
			OR DELETED.出勤時間開始3          <> INSERTED.出勤時間開始3          
			OR DELETED.出勤時間終了3          <> INSERTED.出勤時間終了3          
			OR DELETED.出勤区分4              <> INSERTED.出勤区分4              
			OR DELETED.出勤時間開始4          <> INSERTED.出勤時間開始4          
			OR DELETED.出勤時間終了4          <> INSERTED.出勤時間終了4          
			OR DELETED.出勤区分5              <> INSERTED.出勤区分5              
			OR DELETED.出勤時間開始5          <> INSERTED.出勤時間開始5          
			OR DELETED.出勤時間終了5          <> INSERTED.出勤時間終了5          
			OR DELETED.出勤区分6              <> INSERTED.出勤区分6              
			OR DELETED.出勤時間開始6          <> INSERTED.出勤時間開始6          
			OR DELETED.出勤時間終了6          <> INSERTED.出勤時間終了6          
			OR DELETED.出勤区分7              <> INSERTED.出勤区分7              
			OR DELETED.出勤時間開始7          <> INSERTED.出勤時間開始7          
			OR DELETED.出勤時間終了7          <> INSERTED.出勤時間終了7          
			OR DELETED.基本開始時間0          <> INSERTED.基本開始時間0          
			OR DELETED.基本終了時間0          <> INSERTED.基本終了時間0          
			OR DELETED.基本勤務時間0          <> INSERTED.基本勤務時間0          
			OR DELETED.基本開始時間1          <> INSERTED.基本開始時間1          
			OR DELETED.基本終了時間1          <> INSERTED.基本終了時間1          
			OR DELETED.基本勤務時間1          <> INSERTED.基本勤務時間1          
			OR DELETED.基本開始時間2          <> INSERTED.基本開始時間2          
			OR DELETED.基本終了時間2          <> INSERTED.基本終了時間2          
			OR DELETED.基本勤務時間2          <> INSERTED.基本勤務時間2          
			OR DELETED.基本開始時間3          <> INSERTED.基本開始時間3          
			OR DELETED.基本終了時間3          <> INSERTED.基本終了時間3          
			OR DELETED.基本勤務時間3          <> INSERTED.基本勤務時間3          
			OR DELETED.基本開始時間4          <> INSERTED.基本開始時間4          
			OR DELETED.基本終了時間4          <> INSERTED.基本終了時間4          
			OR DELETED.基本勤務時間4          <> INSERTED.基本勤務時間4          
			OR DELETED.基本開始時間5          <> INSERTED.基本開始時間5          
			OR DELETED.基本終了時間5          <> INSERTED.基本終了時間5          
			OR DELETED.基本勤務時間5          <> INSERTED.基本勤務時間5          
			OR DELETED.基本開始時間6          <> INSERTED.基本開始時間6          
			OR DELETED.基本終了時間6          <> INSERTED.基本終了時間6          
			OR DELETED.基本勤務時間6          <> INSERTED.基本勤務時間6          
			OR DELETED.基本開始時間7          <> INSERTED.基本開始時間7          
			OR DELETED.基本終了時間7          <> INSERTED.基本終了時間7          
			OR DELETED.基本勤務時間7          <> INSERTED.基本勤務時間7          
			OR DELETED.休憩開始時間0          <> INSERTED.休憩開始時間0          
			OR DELETED.休憩終了時間0          <> INSERTED.休憩終了時間0          
			OR DELETED.休憩開始時間1          <> INSERTED.休憩開始時間1          
			OR DELETED.休憩終了時間1          <> INSERTED.休憩終了時間1          
			OR DELETED.休憩開始時間2          <> INSERTED.休憩開始時間2          
			OR DELETED.休憩終了時間2          <> INSERTED.休憩終了時間2          
			OR DELETED.休憩開始時間3          <> INSERTED.休憩開始時間3          
			OR DELETED.休憩終了時間3          <> INSERTED.休憩終了時間3          
			OR DELETED.休憩開始時間4          <> INSERTED.休憩開始時間4          
			OR DELETED.休憩終了時間4          <> INSERTED.休憩終了時間4          
			OR DELETED.休憩開始時間5          <> INSERTED.休憩開始時間5          
			OR DELETED.休憩終了時間5          <> INSERTED.休憩終了時間5          
			OR DELETED.休憩開始時間6          <> INSERTED.休憩開始時間6          
			OR DELETED.休憩終了時間6          <> INSERTED.休憩終了時間6          
			OR DELETED.休憩開始時間7          <> INSERTED.休憩開始時間7          
			OR DELETED.休憩終了時間7          <> INSERTED.休憩終了時間7          
			OR DELETED.本部承認区分           <> INSERTED.本部承認区分           
			OR DELETED.管理区分               <> INSERTED.管理区分               
			OR DELETED.月給                   <> INSERTED.月給                   
			OR DELETED.新月給                 <> INSERTED.新月給                 
			OR DELETED.備考                   <> INSERTED.備考                   
			OR DELETED.管理区分2              <> INSERTED.管理区分2              
			OR DELETED.管理区分3              <> INSERTED.管理区分3              
			OR DELETED.評価                   <> INSERTED.評価                   
			OR DELETED.交通費上限             <> INSERTED.交通費上限             
			OR DELETED.ﾀｲﾑﾚｺｰﾀﾞｰﾊﾟｽﾜｰﾄﾞ       <> INSERTED.ﾀｲﾑﾚｺｰﾀﾞｰﾊﾟｽﾜｰﾄﾞ       
			OR DELETED.研修者区分             <> INSERTED.研修者区分             
			OR DELETED.研修完了日             <> INSERTED.研修完了日             
			OR DELETED.研修期間設定区分       <> INSERTED.研修期間設定区分       
			OR DELETED.研修期間区分           <> INSERTED.研修期間区分           
			OR DELETED.研修在籍期間月日区分   <> INSERTED.研修在籍期間月日区分   
			OR DELETED.研修期間               <> INSERTED.研修期間               
			OR DELETED.出勤ｼﾌﾄﾊﾟﾀｰﾝCD0        <> INSERTED.出勤ｼﾌﾄﾊﾟﾀｰﾝCD0        
			OR DELETED.出勤ｼﾌﾄﾊﾟﾀｰﾝCD1        <> INSERTED.出勤ｼﾌﾄﾊﾟﾀｰﾝCD1        
			OR DELETED.出勤ｼﾌﾄﾊﾟﾀｰﾝCD2        <> INSERTED.出勤ｼﾌﾄﾊﾟﾀｰﾝCD2        
			OR DELETED.出勤ｼﾌﾄﾊﾟﾀｰﾝCD3        <> INSERTED.出勤ｼﾌﾄﾊﾟﾀｰﾝCD3        
			OR DELETED.出勤ｼﾌﾄﾊﾟﾀｰﾝCD4        <> INSERTED.出勤ｼﾌﾄﾊﾟﾀｰﾝCD4        
			OR DELETED.出勤ｼﾌﾄﾊﾟﾀｰﾝCD5        <> INSERTED.出勤ｼﾌﾄﾊﾟﾀｰﾝCD5        
			OR DELETED.出勤ｼﾌﾄﾊﾟﾀｰﾝCD6        <> INSERTED.出勤ｼﾌﾄﾊﾟﾀｰﾝCD6        
			OR DELETED.出勤ｼﾌﾄﾊﾟﾀｰﾝCD7        <> INSERTED.出勤ｼﾌﾄﾊﾟﾀｰﾝCD7        
			OR DELETED.休憩開始時間0_2        <> INSERTED.休憩開始時間0_2        
			OR DELETED.休憩終了時間0_2        <> INSERTED.休憩終了時間0_2        
			OR DELETED.休憩開始時間0_3        <> INSERTED.休憩開始時間0_3        
			OR DELETED.休憩終了時間0_3        <> INSERTED.休憩終了時間0_3        
			OR DELETED.休憩開始時間1_2        <> INSERTED.休憩開始時間1_2        
			OR DELETED.休憩終了時間1_2        <> INSERTED.休憩終了時間1_2        
			OR DELETED.休憩開始時間1_3        <> INSERTED.休憩開始時間1_3        
			OR DELETED.休憩終了時間1_3        <> INSERTED.休憩終了時間1_3        
			OR DELETED.休憩開始時間2_2        <> INSERTED.休憩開始時間2_2        
			OR DELETED.休憩終了時間2_2        <> INSERTED.休憩終了時間2_2        
			OR DELETED.休憩開始時間2_3        <> INSERTED.休憩開始時間2_3        
			OR DELETED.休憩終了時間2_3        <> INSERTED.休憩終了時間2_3        
			OR DELETED.休憩開始時間3_2        <> INSERTED.休憩開始時間3_2        
			OR DELETED.休憩終了時間3_2        <> INSERTED.休憩終了時間3_2        
			OR DELETED.休憩開始時間3_3        <> INSERTED.休憩開始時間3_3        
			OR DELETED.休憩終了時間3_3        <> INSERTED.休憩終了時間3_3        
			OR DELETED.休憩開始時間4_2        <> INSERTED.休憩開始時間4_2        
			OR DELETED.休憩終了時間4_2        <> INSERTED.休憩終了時間4_2        
			OR DELETED.休憩開始時間4_3        <> INSERTED.休憩開始時間4_3        
			OR DELETED.休憩終了時間4_3        <> INSERTED.休憩終了時間4_3        
			OR DELETED.休憩開始時間5_2        <> INSERTED.休憩開始時間5_2        
			OR DELETED.休憩終了時間5_2        <> INSERTED.休憩終了時間5_2        
			OR DELETED.休憩開始時間5_3        <> INSERTED.休憩開始時間5_3        
			OR DELETED.休憩終了時間5_3        <> INSERTED.休憩終了時間5_3        
			OR DELETED.休憩開始時間6_2        <> INSERTED.休憩開始時間6_2        
			OR DELETED.休憩終了時間6_2        <> INSERTED.休憩終了時間6_2        
			OR DELETED.休憩開始時間6_3        <> INSERTED.休憩開始時間6_3        
			OR DELETED.休憩終了時間6_3        <> INSERTED.休憩終了時間6_3        
			OR DELETED.休憩開始時間7_2        <> INSERTED.休憩開始時間7_2        
			OR DELETED.休憩終了時間7_2        <> INSERTED.休憩終了時間7_2        
			OR DELETED.休憩開始時間7_3        <> INSERTED.休憩開始時間7_3        
			OR DELETED.休憩終了時間7_3        <> INSERTED.休憩終了時間7_3        
			OR DELETED.労働時間警告管理設定CD <> INSERTED.労働時間警告管理設定CD 
			OR DELETED.人件費警告金額_万円    <> INSERTED.人件費警告金額_万円    
			OR DELETED.パスポート有効期間開始 <> INSERTED.パスポート有効期間開始 
			OR DELETED.パスポート有効期間終了 <> INSERTED.パスポート有効期間終了 
			OR DELETED.ビザ有効期間開始       <> INSERTED.ビザ有効期間開始       
			OR DELETED.ビザ有効期間終了       <> INSERTED.ビザ有効期間終了       
			OR DELETED.在留有効期間開始       <> INSERTED.在留有効期間開始       
			OR DELETED.在留有効期間終了       <> INSERTED.在留有効期間終了       
			OR DELETED.新交通費開始日         <> INSERTED.新交通費開始日         
			OR DELETED.新交通費               <> INSERTED.新交通費               
			OR DELETED.表示用社員CD           <> INSERTED.表示用社員CD           
			OR DELETED.適用開始日付           <> INSERTED.適用開始日付           
			OR DELETED.適用終了日付           <> INSERTED.適用終了日付           
			OR DELETED.変動単価対象外金額     <> INSERTED.変動単価対象外金額     
			OR DELETED.定額残業金額           <> INSERTED.定額残業金額           
			OR DELETED.定額残業時間           <> INSERTED.定額残業時間           
			OR DELETED.手当1金額              <> INSERTED.手当1金額              
			OR DELETED.手当2金額              <> INSERTED.手当2金額              
			OR DELETED.手当3金額              <> INSERTED.手当3金額              
			OR DELETED.手当4金額              <> INSERTED.手当4金額              
			OR DELETED.手当5金額              <> INSERTED.手当5金額              
			OR DELETED.控除1金額              <> INSERTED.控除1金額              
			OR DELETED.控除2金額              <> INSERTED.控除2金額              
			OR DELETED.控除3金額              <> INSERTED.控除3金額              
			OR DELETED.控除4金額              <> INSERTED.控除4金額              
			OR DELETED.控除5金額              <> INSERTED.控除5金額              
			OR DELETED.交通費適用区分         <> INSERTED.交通費適用区分         
			OR DELETED.通勤距離               <> INSERTED.通勤距離               
			OR DELETED.研修単価区分           <> INSERTED.研修単価区分           
			OR DELETED.研修時給               <> INSERTED.研修時給               
			OR DELETED.研修日給               <> INSERTED.研修日給               
			OR DELETED.研修完了予定日         <> INSERTED.研修完了予定日         
			OR DELETED.変形労働ﾊﾟﾀｰﾝCD        <> INSERTED.変形労働ﾊﾟﾀｰﾝCD        
			OR DELETED.所定時間               <> INSERTED.所定時間               
			OR DELETED.有休ﾊﾟﾀｰﾝCD            <> INSERTED.有休ﾊﾟﾀｰﾝCD            
			OR DELETED.適用ｺﾒﾝﾄ               <> INSERTED.適用ｺﾒﾝﾄ               
			OR INSERTED.企業CD IS NULL
	
	/***********************************
	*  M_履歴_社員の登録処理  *
	************************************/
	/* DELETEDテーブルからデータ取得 */
	IF @Kigyo IS NOT Null
	BEGIN
		INSERT INTO M_履歴_社員
			(
            企業CD
            , 社員CD
            , 社員区分
            , ID番号
            , 氏名
            , ｶﾅ氏名
            , 性別
            , 既婚情報
            , 控除
            , 応援区分
            , ｼﾌﾄ用ﾗﾝｸ
            , 出退勤管理区分
            , 生年月日
            , 郵便番号
            , 住所1
            , 住所2
            , 電話番号
            , 携帯電話番号
            , ﾒｰﾙｱﾄﾞﾚｽ
            , 入社年月日
            , 退社年月日
            , 新店舗開始日
            , 店舗CD
            , 部署CD
            , 新店舗CD
            , 新部署CD
            , 給与区分
            , 新単価開始日
            , 日給
            , 基本単価
            , 単価1
            , 単価2
            , 単価3
            , 単価4
            , 単価UP適用区分
            , 新日給
            , 新基本単価
            , 新単価1
            , 新単価2
            , 新単価3
            , 新単価4
            , 新単価UP適用区分
            , 交通費区分
            , 交通費
            , 出勤区分0
            , 出勤時間開始0
            , 出勤時間終了0
            , 出勤区分1
            , 出勤時間開始1
            , 出勤時間終了1
            , 出勤区分2
            , 出勤時間開始2
            , 出勤時間終了2
            , 出勤区分3
            , 出勤時間開始3
            , 出勤時間終了3
            , 出勤区分4
            , 出勤時間開始4
            , 出勤時間終了4
            , 出勤区分5
            , 出勤時間開始5
            , 出勤時間終了5
            , 出勤区分6
            , 出勤時間開始6
            , 出勤時間終了6
            , 出勤区分7
            , 出勤時間開始7
            , 出勤時間終了7
            , 基本開始時間0
            , 基本終了時間0
            , 基本勤務時間0
            , 基本開始時間1
            , 基本終了時間1
            , 基本勤務時間1
            , 基本開始時間2
            , 基本終了時間2
            , 基本勤務時間2
            , 基本開始時間3
            , 基本終了時間3
            , 基本勤務時間3
            , 基本開始時間4
            , 基本終了時間4
            , 基本勤務時間4
            , 基本開始時間5
            , 基本終了時間5
            , 基本勤務時間5
            , 基本開始時間6
            , 基本終了時間6
            , 基本勤務時間6
            , 基本開始時間7
            , 基本終了時間7
            , 基本勤務時間7
            , 休憩開始時間0
            , 休憩終了時間0
            , 休憩開始時間1
            , 休憩終了時間1
            , 休憩開始時間2
            , 休憩終了時間2
            , 休憩開始時間3
            , 休憩終了時間3
            , 休憩開始時間4
            , 休憩終了時間4
            , 休憩開始時間5
            , 休憩終了時間5
            , 休憩開始時間6
            , 休憩終了時間6
            , 休憩開始時間7
            , 休憩終了時間7
            , 本部承認区分
            , 管理区分
            , 月給
            , 新月給
            , 備考
            , 管理区分2
            , 管理区分3
            , 評価
            , 交通費上限
            , ﾀｲﾑﾚｺｰﾀﾞｰﾊﾟｽﾜｰﾄﾞ
            , 研修者区分
            , 研修完了日
            , 研修期間設定区分
            , 研修期間区分
            , 研修在籍期間月日区分
            , 研修期間
            , 出勤ｼﾌﾄﾊﾟﾀｰﾝCD0
            , 出勤ｼﾌﾄﾊﾟﾀｰﾝCD1
            , 出勤ｼﾌﾄﾊﾟﾀｰﾝCD2
            , 出勤ｼﾌﾄﾊﾟﾀｰﾝCD3
            , 出勤ｼﾌﾄﾊﾟﾀｰﾝCD4
            , 出勤ｼﾌﾄﾊﾟﾀｰﾝCD5
            , 出勤ｼﾌﾄﾊﾟﾀｰﾝCD6
            , 出勤ｼﾌﾄﾊﾟﾀｰﾝCD7
            , 休憩開始時間0_2
            , 休憩終了時間0_2
            , 休憩開始時間0_3
            , 休憩終了時間0_3
            , 休憩開始時間1_2
            , 休憩終了時間1_2
            , 休憩開始時間1_3
            , 休憩終了時間1_3
            , 休憩開始時間2_2
            , 休憩終了時間2_2
            , 休憩開始時間2_3
            , 休憩終了時間2_3
            , 休憩開始時間3_2
            , 休憩終了時間3_2
            , 休憩開始時間3_3
            , 休憩終了時間3_3
            , 休憩開始時間4_2
            , 休憩終了時間4_2
            , 休憩開始時間4_3
            , 休憩終了時間4_3
            , 休憩開始時間5_2
            , 休憩終了時間5_2
            , 休憩開始時間5_3
            , 休憩終了時間5_3
            , 休憩開始時間6_2
            , 休憩終了時間6_2
            , 休憩開始時間6_3
            , 休憩終了時間6_3
            , 休憩開始時間7_2
            , 休憩終了時間7_2
            , 休憩開始時間7_3
            , 休憩終了時間7_3
            , 労働時間警告管理設定CD
            , 人件費警告金額_万円
            , パスポート有効期間開始
            , パスポート有効期間終了
            , ビザ有効期間開始
            , ビザ有効期間終了
            , 在留有効期間開始
            , 在留有効期間終了
            , 新交通費開始日
            , 新交通費
            , 表示用社員CD
            , 適用開始日付
            , 適用終了日付
            , 変動単価対象外金額
            , 定額残業金額
            , 定額残業時間
            , 手当1金額
            , 手当2金額
            , 手当3金額
            , 手当4金額
            , 手当5金額
            , 控除1金額
            , 控除2金額
            , 控除3金額
            , 控除4金額
            , 控除5金額
            , 交通費適用区分
            , 通勤距離
            , 研修単価区分
            , 研修時給
            , 研修日給
            , 研修完了予定日
            , 変形労働ﾊﾟﾀｰﾝCD
            , 所定時間
            , 有休ﾊﾟﾀｰﾝCD
            , 適用ｺﾒﾝﾄ
            , ﾕｰｻﾞID
            , 更新日付
			)
		SELECT
            企業CD
            , 社員CD
            , 社員区分
            , ID番号
            , 氏名
            , ｶﾅ氏名
            , 性別
            , 既婚情報
            , 控除
            , 応援区分
            , ｼﾌﾄ用ﾗﾝｸ
            , 出退勤管理区分
            , 生年月日
            , 郵便番号
            , 住所1
            , 住所2
            , 電話番号
            , 携帯電話番号
            , ﾒｰﾙｱﾄﾞﾚｽ
            , 入社年月日
            , 退社年月日
            , 新店舗開始日
            , 店舗CD
            , 部署CD
            , 新店舗CD
            , 新部署CD
            , 給与区分
            , 新単価開始日
            , 日給
            , 基本単価
            , 単価1
            , 単価2
            , 単価3
            , 単価4
            , 単価UP適用区分
            , 新日給
            , 新基本単価
            , 新単価1
            , 新単価2
            , 新単価3
            , 新単価4
            , 新単価UP適用区分
            , 交通費区分
            , 交通費
            , 出勤区分0
            , 出勤時間開始0
            , 出勤時間終了0
            , 出勤区分1
            , 出勤時間開始1
            , 出勤時間終了1
            , 出勤区分2
            , 出勤時間開始2
            , 出勤時間終了2
            , 出勤区分3
            , 出勤時間開始3
            , 出勤時間終了3
            , 出勤区分4
            , 出勤時間開始4
            , 出勤時間終了4
            , 出勤区分5
            , 出勤時間開始5
            , 出勤時間終了5
            , 出勤区分6
            , 出勤時間開始6
            , 出勤時間終了6
            , 出勤区分7
            , 出勤時間開始7
            , 出勤時間終了7
            , 基本開始時間0
            , 基本終了時間0
            , 基本勤務時間0
            , 基本開始時間1
            , 基本終了時間1
            , 基本勤務時間1
            , 基本開始時間2
            , 基本終了時間2
            , 基本勤務時間2
            , 基本開始時間3
            , 基本終了時間3
            , 基本勤務時間3
            , 基本開始時間4
            , 基本終了時間4
            , 基本勤務時間4
            , 基本開始時間5
            , 基本終了時間5
            , 基本勤務時間5
            , 基本開始時間6
            , 基本終了時間6
            , 基本勤務時間6
            , 基本開始時間7
            , 基本終了時間7
            , 基本勤務時間7
            , 休憩開始時間0
            , 休憩終了時間0
            , 休憩開始時間1
            , 休憩終了時間1
            , 休憩開始時間2
            , 休憩終了時間2
            , 休憩開始時間3
            , 休憩終了時間3
            , 休憩開始時間4
            , 休憩終了時間4
            , 休憩開始時間5
            , 休憩終了時間5
            , 休憩開始時間6
            , 休憩終了時間6
            , 休憩開始時間7
            , 休憩終了時間7
            , 本部承認区分
            , 管理区分
            , 月給
            , 新月給
            , 備考
            , 管理区分2
            , 管理区分3
            , 評価
            , 交通費上限
            , ﾀｲﾑﾚｺｰﾀﾞｰﾊﾟｽﾜｰﾄﾞ
            , 研修者区分
            , 研修完了日
            , 研修期間設定区分
            , 研修期間区分
            , 研修在籍期間月日区分
            , 研修期間
            , 出勤ｼﾌﾄﾊﾟﾀｰﾝCD0
            , 出勤ｼﾌﾄﾊﾟﾀｰﾝCD1
            , 出勤ｼﾌﾄﾊﾟﾀｰﾝCD2
            , 出勤ｼﾌﾄﾊﾟﾀｰﾝCD3
            , 出勤ｼﾌﾄﾊﾟﾀｰﾝCD4
            , 出勤ｼﾌﾄﾊﾟﾀｰﾝCD5
            , 出勤ｼﾌﾄﾊﾟﾀｰﾝCD6
            , 出勤ｼﾌﾄﾊﾟﾀｰﾝCD7
            , 休憩開始時間0_2
            , 休憩終了時間0_2
            , 休憩開始時間0_3
            , 休憩終了時間0_3
            , 休憩開始時間1_2
            , 休憩終了時間1_2
            , 休憩開始時間1_3
            , 休憩終了時間1_3
            , 休憩開始時間2_2
            , 休憩終了時間2_2
            , 休憩開始時間2_3
            , 休憩終了時間2_3
            , 休憩開始時間3_2
            , 休憩終了時間3_2
            , 休憩開始時間3_3
            , 休憩終了時間3_3
            , 休憩開始時間4_2
            , 休憩終了時間4_2
            , 休憩開始時間4_3
            , 休憩終了時間4_3
            , 休憩開始時間5_2
            , 休憩終了時間5_2
            , 休憩開始時間5_3
            , 休憩終了時間5_3
            , 休憩開始時間6_2
            , 休憩終了時間6_2
            , 休憩開始時間6_3
            , 休憩終了時間6_3
            , 休憩開始時間7_2
            , 休憩終了時間7_2
            , 休憩開始時間7_3
            , 休憩終了時間7_3
            , 労働時間警告管理設定CD
            , 人件費警告金額_万円
            , パスポート有効期間開始
            , パスポート有効期間終了
            , ビザ有効期間開始
            , ビザ有効期間終了
            , 在留有効期間開始
            , 在留有効期間終了
            , 新交通費開始日
            , 新交通費
            , 表示用社員CD
            , 適用開始日付
            , 適用終了日付
            , 変動単価対象外金額
            , 定額残業金額
            , 定額残業時間
            , 手当1金額
            , 手当2金額
            , 手当3金額
            , 手当4金額
            , 手当5金額
            , 控除1金額
            , 控除2金額
            , 控除3金額
            , 控除4金額
            , 控除5金額
            , 交通費適用区分
            , 通勤距離
            , 研修単価区分
            , 研修時給
            , 研修日給
            , 研修完了予定日
            , 変形労働ﾊﾟﾀｰﾝCD
            , 所定時間
            , 有休ﾊﾟﾀｰﾝCD
            , 適用ｺﾒﾝﾄ
            , ﾕｰｻﾞID
            , 更新日付
		FROM DELETED
	END
	
	/***********************************
	*  Z_従業員情報更新管理の更新処理  *
	************************************/
	-- 削除時
	IF @DelCnt > 0 And @InsCnt = 0
	BEGIN
		UPDATE 
			Z_従業員情報更新管理
		SET
			 ﾕｰｻﾞID = 'system'
			,更新日付 = @varSysDateFull
		FROM
			DELETED
		WHERE
			Z_従業員情報更新管理.企業CD = DELETED.企業CD
		AND Z_従業員情報更新管理.店舗CD = (CASE WHEN DELETED.新店舗開始日 > @varSysDate THEN DELETED.店舗CD ELSE DELETED.新店舗CD END)
	END
	-- 更新時
	IF @DelCnt > 0 And @InsCnt > 0
	BEGIN
		UPDATE 
			Z_従業員情報更新管理
		SET
			 ﾕｰｻﾞID = 'system'
			,更新日付 = @varSysDateFull
		FROM
			(
			SELECT
				 DELETED.企業CD
				,CASE WHEN DELETED.新店舗開始日 > @varSysDate THEN DELETED.店舗CD ELSE DELETED.新店舗CD END AS 店舗CD
			FROM
				DELETED
			UNION
			SELECT DISTINCT
				 M_店舗.企業CD
				,ISNULL(M_従業員別応援先店舗.応援先店舗CD, M_店舗.店舗CD) AS 店舗CD
			FROM
				DELETED
			LEFT JOIN
				M_店舗 WITH(NOLOCK)
			ON
				M_店舗.企業CD = DELETED.企業CD
			LEFT JOIN
				M_従業員別応援先店舗 WITH(NOLOCK)
			ON
				M_従業員別応援先店舗.企業CD = DELETED.企業CD
			AND	M_従業員別応援先店舗.社員CD = DELETED.社員CD
			WHERE
				DELETED.応援区分 = 1
			) AS TMP
		WHERE
			Z_従業員情報更新管理.企業CD = TMP.企業CD
		AND Z_従業員情報更新管理.店舗CD = TMP.店舗CD
		
		INSERT INTO
		Z_従業員情報更新管理
		(
			 企業CD
			,店舗CD
			,ﾕｰｻﾞID
			,更新日付
		)
		SELECT
			 TMP.企業CD
			,TMP.店舗CD
			,'system'
			,@varSysDateFull
		FROM
			(
			SELECT
				 DELETED.企業CD
				,CASE WHEN DELETED.新店舗開始日 > @varSysDate THEN DELETED.店舗CD ELSE DELETED.新店舗CD END AS 店舗CD
			FROM
				DELETED
			UNION
			SELECT DISTINCT
				 M_店舗.企業CD
				,ISNULL(M_従業員別応援先店舗.応援先店舗CD, M_店舗.店舗CD) AS 店舗CD
			FROM
				DELETED
			LEFT JOIN
				M_店舗 WITH(NOLOCK)
			ON
				M_店舗.企業CD = DELETED.企業CD
			LEFT JOIN
				M_従業員別応援先店舗 WITH(NOLOCK)
			ON
				M_従業員別応援先店舗.企業CD = DELETED.企業CD
			AND	M_従業員別応援先店舗.社員CD = DELETED.社員CD
			WHERE
				DELETED.応援区分 = 1
			) AS TMP
		WHERE
			NOT EXISTS (
				SELECT * FROM Z_従業員情報更新管理
				WHERE Z_従業員情報更新管理.企業CD = TMP.企業CD
				AND Z_従業員情報更新管理.店舗CD = TMP.店舗CD
			)
	END
	-- 登録または更新時
	IF @InsCnt > 0
	BEGIN
		UPDATE 
			Z_従業員情報更新管理
		SET
			 ﾕｰｻﾞID = TMP.ﾕｰｻﾞID
			,更新日付 = TMP.更新日付
		FROM
			(
			SELECT
				 INSERTED.企業CD
				,CASE WHEN INSERTED.新店舗開始日 > @varSysDate THEN INSERTED.店舗CD ELSE INSERTED.新店舗CD END AS 店舗CD
				,INSERTED.ﾕｰｻﾞID
				,INSERTED.更新日付
			FROM
				INSERTED
			UNION
			SELECT
				 VM_従業員別応援先店舗.企業CD
				,VM_従業員別応援先店舗.応援先店舗CD AS 店舗CD
				,INSERTED.ﾕｰｻﾞID
				,INSERTED.更新日付
			FROM
				VM_従業員別応援先店舗 WITH(NOLOCK)
			INNER JOIN
				INSERTED
			ON
				INSERTED.企業CD = VM_従業員別応援先店舗.企業CD
			AND	INSERTED.社員CD = VM_従業員別応援先店舗.社員CD
			AND	INSERTED.応援区分 = 1
			) AS TMP
		WHERE
			Z_従業員情報更新管理.企業CD = TMP.企業CD
		AND Z_従業員情報更新管理.店舗CD = TMP.店舗CD
		
		INSERT INTO
		Z_従業員情報更新管理
		(
			 企業CD
			,店舗CD
			,ﾕｰｻﾞID
			,更新日付
		)
		SELECT
			 TMP.企業CD
			,TMP.店舗CD
			,TMP.ﾕｰｻﾞID
			,TMP.更新日付
		FROM
			(
			SELECT
				 INSERTED.企業CD
				,CASE WHEN INSERTED.新店舗開始日 > @varSysDate THEN INSERTED.店舗CD ELSE INSERTED.新店舗CD END AS 店舗CD
				,INSERTED.ﾕｰｻﾞID
				,INSERTED.更新日付
			FROM
				INSERTED
			UNION
			SELECT
				 VM_従業員別応援先店舗.企業CD
				,VM_従業員別応援先店舗.応援先店舗CD AS 店舗CD
				,INSERTED.ﾕｰｻﾞID
				,INSERTED.更新日付
			FROM
				VM_従業員別応援先店舗 WITH(NOLOCK)
			INNER JOIN
				INSERTED
			ON
				INSERTED.企業CD = VM_従業員別応援先店舗.企業CD
			AND	INSERTED.社員CD = VM_従業員別応援先店舗.社員CD
			AND	INSERTED.応援区分 = 1
			) AS TMP
		WHERE
			NOT EXISTS (
				SELECT * FROM Z_従業員情報更新管理
				WHERE Z_従業員情報更新管理.企業CD = TMP.企業CD
				AND Z_従業員情報更新管理.店舗CD = TMP.店舗CD
			)
	END

SET NOCOUNT OFF

GO

