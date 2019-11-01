if exists (select * from sysobjects where id = object_id('PG_在庫引当') and sysstat & 0xf = 4)
	drop procedure PG_在庫引当
GO

/*************************************************************************
'*  関数名        : PG_在庫引当
'*  版数          : 001
'*  機能概要      : 出荷データより在庫引当を行う
'*  備考          : [gjp110]出荷データ更新からの起動
'*  更新履歴      : 2010/10/07 Rev 10.10.7  新規作成  by M.Iiduka
'*  更新履歴      : 2011/07/05 Rev 11.7.5   伝票訂正で入出庫FにINSERTされるパターンにバグ有り  by M.Iiduka
'*                : Rev 19.4.24  引数の桁数を[WG_卸在庫引当食材]の項目長に合わせる　by 川村
'************************************************************************/

CREATE PROCEDURE PG_在庫引当
	 @SessionID  varchar(60)                            /* ｾｯｼｮﾝID */
	,@CreateDate varchar(26)                            /* 作成日時(yyyy/mm/dd hh:mm:ss.999999) */

AS
SET NoCount ON

/*------------------------------------------------------------------------*/
/*                             ワーク定義                                 */
/*------------------------------------------------------------------------*/
DECLARE @errcd                         int                   --エラーコード
DECLARE @errcd_gyo                     varchar(6)            --エラーコード(在庫データなし行番号)
DECLARE @agstrQuery                    nvarchar(4000)        --SQL文
DECLARE @agstrOrderBy                  varchar(50)           --ORDER BY文
DECLARE @mon_ShoriSuryo                money                 --処理数量
DECLARE @mon_Count                     money                 --レコード数
DECLARE @mon_Count_hikiate             money                 --レコード数（引当F）
DECLARE @mon_Count_nyushukko           money                 --レコード数（入出庫F）

/*ｶｰｿﾙ用(WG_卸在庫引当食材)*/
DECLARE @num_ZaikoKanriKubun1_wk       numeric(1,0)          --在庫管理区分1
DECLARE @num_ZaikoKanriKubun2_wk       numeric(1,0)          --在庫管理区分2
DECLARE @num_ShiiresakiCode_wk         numeric(8,0)          --仕入先CD
DECLARE @ver_GyosyaSyokuzaiCode_wk     varchar(13)           --業者食材CD
DECLARE @num_EigyoshoCode_wk           numeric(3,0)          --営業所CD
DECLARE @num_KigyoCode_wk              numeric(8,0)          --企業CD
DECLARE @num_TenpoCode_wk              numeric(8,0)          --店舗CD
DECLARE @num_DataKubun_wk              numeric(1,0)          --データ区分
DECLARE @mon_Suryo_wk                  money                 --数量
DECLARE @num_KigyoDenpyoNumber_wk      numeric(8,0)          --企業伝票番号
DECLARE @num_GyoNumber_wk              numeric(1,0)          --行番号
DECLARE @var_Nengappi_wk               varchar(10)           --年月日
DECLARE @num_SyukkaKanoKigen_wk        numeric(4,0)          --出荷可能期限
DECLARE @var_UserId_wk                 varchar(8)            --ﾕｰｻﾞID
DECLARE @var_CreateDate_wk             varchar(19)           --作成日時

/*ｶｰｿﾙ用(G_卸在庫F)*/
DECLARE @ver_LotNumber                 varchar(20)           --ロット番号
DECLARE @ver_Shomikigen                varchar(10)           --賞味期限
DECLARE @mon_Rironzan                  money                 --理論残
DECLARE @num_ShiiresakiCode            numeric(8,0)          --仕入先CD
DECLARE @ver_GyosyaSyokuzaiCode        varchar(13)           --業者食材CD
DECLARE @num_EigyoshoCode              numeric(3,0)          --営業所CD
DECLARE @num_KigyoCode                 numeric(8,0)          --企業CD
DECLARE @num_SuryoFlag                 numeric(1,0)          --数量ﾌﾗｸﾞ
DECLARE @num_SuryoZeroFlag             numeric(1,0)          --数量ﾌﾗｸﾞ

/*ｶｰｿﾙ用(G_卸在庫引当F)*/
DECLARE @ver_LotNumber_hikiate         varchar(20)           --ロット番号
DECLARE @ver_Shomikigen_hikiate        varchar(10)           --賞味期限
DECLARE @mon_Suryo_hikiate             money                 --数量
DECLARE @mon_Suryo_hikiate_all         money                 --数量・伝票計
DECLARE @num_SuryoFlag_hikiate         numeric(1,0)          --数量ﾌﾗｸﾞ

/*処理変数(G_卸在庫入出庫F)*/
DECLARE @mon_Suryo_nyushukko           money                 --数量

/*処理変数(G_卸在庫F)*/
DECLARE @ver_LotNumber_end             varchar(20)           --ロット番号
DECLARE @ver_Shomikigen_end            varchar(10)           --賞味期限
DECLARE @num_ShiiresakiCode_end        numeric(8,0)          --仕入先CD
DECLARE @ver_GyosyaSyokuzaiCode_end    varchar(13)           --業者食材CD
DECLARE @num_EigyoshoCode_end          numeric(3,0)          --営業所CD
DECLARE @num_KigyoCode_end             numeric(8,0)          --企業CD

/*------------------------------------------------------------------------*/
/*                                 処理                                   */
/*------------------------------------------------------------------------*/
SET @errcd_gyo = ''

--◆①[WG_卸在庫引当食材]カーソル定義◆
DECLARE csrHikiateSyokuzai CURSOR  FOR

	SELECT 
		在庫管理区分1,
		在庫管理区分2,
		仕入先CD,
		業者食材CD,
		営業所CD,
		企業CD,
		店舗CD,
		2 データ区分,
		SUM(CASE WHEN データ区分=0 THEN -数量 ELSE 数量 END),
		企業伝票番号,
		MIN(行番号),
		年月日,
		出荷可能期限,
		ﾕｰｻﾞID,
		作成日時
	FROM 
		WG_卸在庫引当食材
	WHERE
		SESSIONID = @SessionID           AND
		作成日時 = @CreateDate           AND
		在庫管理区分1 <> 0                    --在庫管理区分1=0(在庫管理対象外)
	GROUP BY
		在庫管理区分1,
		在庫管理区分2,
		仕入先CD,
		業者食材CD,
		営業所CD,
		企業CD,
		店舗CD,
		企業伝票番号,
		年月日,
		出荷可能期限,
		ﾕｰｻﾞID,
		作成日時
		
--◆◆◆①[WG_卸在庫引当食材]カーソルのオープン◆◆◆
OPEN csrHikiateSyokuzai
FETCH NEXT FROM csrHikiateSyokuzai INTO
	 @num_ZaikoKanriKubun1_wk,@num_ZaikoKanriKubun2_wk,@num_ShiiresakiCode_wk,@ver_GyosyaSyokuzaiCode_wk,@num_EigyoshoCode_wk
	,@num_KigyoCode_wk,@num_TenpoCode_wk,@num_DataKubun_wk,@mon_Suryo_wk,@num_KigyoDenpyoNumber_wk,@num_GyoNumber_wk,@var_Nengappi_wk
	,@num_SyukkaKanoKigen_wk,@var_UserId_wk,@var_CreateDate_wk

--●①取得数が0の場合エラー
IF @@FETCH_STATUS = -1 
	BEGIN
		--◆①[WG_卸在庫引当食材]カーソルを閉じる◆
		CLOSE csrHikiateSyokuzai

		--◆①[WG_卸在庫引当食材]カーソルを削除◆
		DEALLOCATE csrHikiateSyokuzai
		
		RETURN 100
	END

WHILE @@FETCH_STATUS <> -1
BEGIN --BEGIN★★★①取得レコード数(明細)分繰り返す★★★

	--伝票区分、数量調整
	IF @mon_Suryo_wk < 0
		BEGIN
			SET @mon_Suryo_wk = -@mon_Suryo_wk
			IF @num_DataKubun_wk = 0
				SET @num_DataKubun_wk = 2
			ELSE
				SET @num_DataKubun_wk = 0
		END

	SET @mon_Count_hikiate = 0
	SET @mon_Suryo_hikiate_all = ''
	--◆◆◆[G_卸在庫引当F]にデータがあれば引当なし、数量更新◆◆◆
	SELECT
		@mon_Count_hikiate = COUNT(引当数量),
		@mon_Suryo_hikiate_all = SUM(引当数量)
	FROM 
		G_卸在庫引当F
	WHERE
		仕入先CD = @num_ShiiresakiCode_wk           AND
		企業CD = @num_KigyoCode_wk                  AND
		営業所CD = @num_EigyoshoCode_wk             AND
		企業伝票番号 = @num_KigyoDenpyoNumber_wk    AND
		業者食材CD = @ver_GyosyaSyokuzaiCode_wk     AND
		年月日 = @var_Nengappi_wk

	IF  @mon_Count_hikiate <> 0 AND
		(@mon_Suryo_hikiate_all >= @mon_Suryo_wk AND @num_DataKubun_wk = 0) OR (@mon_Suryo_hikiate_all >= -@mon_Suryo_wk AND @num_DataKubun_wk = 2)
	BEGIN --●●●●●●●●↓伝票更新の場合⇒数量更新↓●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●

		SET @agstrQuery = 'SELECT' +
						  ' ロット番号,賞味期限,引当数量 ' +
						  ',CASE WHEN 引当数量>=0 THEN 0 ELSE 1 END 数量ﾏｲﾅｽﾌﾗｸﾞ ' +
		                  'FROM G_卸在庫引当F ' +
		                  'WHERE 仕入先CD = ' + CONVERT(VARCHAR,@num_ShiiresakiCode_wk) + 
		                  ' AND 企業CD = ' + CONVERT(VARCHAR,@num_KigyoCode_wk) + 
		                  ' AND 営業所CD = ' + CONVERT(VARCHAR,@num_EigyoshoCode_wk) + 
		                  ' AND 企業伝票番号 = ' + CONVERT(VARCHAR,@num_KigyoDenpyoNumber_wk) + 
		                  ' AND 業者食材CD = ''' + CONVERT(VARCHAR,@ver_GyosyaSyokuzaiCode_wk) + '''' +
		                  ' AND 年月日 = ''' + CONVERT(VARCHAR,@var_Nengappi_wk) + ''''
		--***出荷
		IF @num_DataKubun_wk = 0 
			SET @agstrQuery = @agstrQuery + ' ORDER BY 数量ﾏｲﾅｽﾌﾗｸﾞ DESC,賞味期限,引当数量     '
		--***返品
		ELSE
			SET @agstrQuery = @agstrQuery + ' ORDER BY 数量ﾏｲﾅｽﾌﾗｸﾞ     ,賞味期限,引当数量 DESC'

		--◆◆◆②[G_卸在庫引当F]カーソル定義◆◆◆
		exec('DECLARE csrOroshiZaikoHikiate CURSOR FOR ' + @agstrQuery)
		
		--◆②[G_卸在庫引当F]カーソルのオープン◆
		OPEN csrOroshiZaikoHikiate
		FETCH NEXT FROM csrOroshiZaikoHikiate INTO
			 @ver_LotNumber_hikiate,@ver_Shomikigen_hikiate,@mon_Suryo_hikiate,@num_SuryoFlag_hikiate

		--処理数量のセット
		--***出荷
		IF @num_DataKubun_wk = 0
			SET @mon_ShoriSuryo = @mon_Suryo_wk
		--***返品
		ELSE
			SET @mon_ShoriSuryo = @mon_Suryo_hikiate_all + @mon_Suryo_wk
			
		--●②取得レコード数分繰り返す●
		WHILE @@FETCH_STATUS <> -1
		BEGIN --BIGIN[1]

			/**********【出荷】***************************************/
			IF @num_DataKubun_wk = 0
				BEGIN
					IF @mon_ShoriSuryo >= @mon_Suryo_hikiate
						BEGIN
							SET @mon_ShoriSuryo = @mon_ShoriSuryo - @mon_Suryo_hikiate
						END
					ELSE
						BEGIN
							--[G_卸在庫引当F]数量更新
							UPDATE
								G_卸在庫引当F
							SET
								引当数量 = @mon_ShoriSuryo
								,ﾕｰｻﾞID = @var_UserId_wk
								,更新日付 = LEFT(@var_CreateDate_wk,19)
							WHERE
								仕入先CD = @num_ShiiresakiCode_wk           AND
								賞味期限 = @ver_Shomikigen_hikiate          AND
								ロット番号 = @ver_LotNumber_hikiate         AND
								企業CD = @num_KigyoCode_wk                  AND
								営業所CD = @num_EigyoshoCode_wk             AND
								企業伝票番号 = @num_KigyoDenpyoNumber_wk    AND
								業者食材CD = @ver_GyosyaSyokuzaiCode_wk     AND
								年月日 = @var_Nengappi_wk
								
							SET @mon_Suryo_wk = @mon_ShoriSuryo
							
							SET @mon_count = 0
							SELECT 
								@mon_count = COUNT(数量)
							FROM 
								G_卸在庫入出庫F
							WHERE
								仕入先CD = @num_ShiiresakiCode_wk           AND
								業者食材CD = @ver_GyosyaSyokuzaiCode_wk     AND
								賞味期限 = @ver_Shomikigen_hikiate          AND
								ロット番号 = @ver_LotNumber_hikiate         AND
								データ種別 = 'S'                            AND
								データ区分 = 0                              AND
								営業所CD = @num_EigyoshoCode_wk             AND
								企業CD = @num_KigyoCode_wk                  AND
								年月日 = @var_Nengappi_wk

							IF @mon_Count = 0
								BEGIN
									INSERT INTO G_卸在庫入出庫F( 
										仕入先CD,業者食材CD,賞味期限,ロット番号,データ種別
										,データ区分,営業所CD,企業CD,年月日,数量,ﾕｰｻﾞID,更新日付
								    )VALUES( 
										@num_ShiiresakiCode_wk
									   ,@ver_GyosyaSyokuzaiCode_wk
									   ,@ver_Shomikigen_hikiate
									   ,@ver_LotNumber_hikiate
									   ,'S'
									   ,0
									   ,@num_EigyoshoCode_wk
							           ,@num_KigyoCode_wk
									   ,@var_Nengappi_wk
									   ,@mon_Suryo_hikiate - @mon_ShoriSuryo
									   ,@var_UserId_wk
									   ,LEFT(@var_CreateDate_wk,19)
									)

									--帳残ファイルを調整数字で更新
									SET @agstrQuery = ''
									SET @agstrQuery = 'UPDATE G_卸在庫入出庫F SET ' +
													  ' 数量 = G_卸在庫入出庫F.数量 - (' + CONVERT(VARCHAR,@mon_Suryo_hikiate) + ') + ' + CONVERT(VARCHAR,@mon_ShoriSuryo) +
									    			  ',ﾕｰｻﾞID = '''  + CONVERT(VARCHAR,@var_UserId_wk) + '''' + 
									                  ',更新日付 = LEFT(''' + CONVERT(VARCHAR,@var_CreateDate_wk) + ''',19) ' + 
									                  'FROM G_卸在庫入出庫F ' +
									                  'INNER JOIN ' +
									                  '    (SELECT TOP 1 * FROM G_卸在庫入出庫F ' +
									                  '    WHERE ' +
									                  '        仕入先CD = ' + CONVERT(VARCHAR,@num_ShiiresakiCode_wk)        + ' AND ' +
									                  '        業者食材CD = ''' + CONVERT(VARCHAR,@ver_GyosyaSyokuzaiCode_wk) + ''' AND ' +
									                  '        賞味期限 = ''' + CONVERT(VARCHAR,@ver_Shomikigen_hikiate) + ''' AND ' +
									                  '        ロット番号 = ''' + CONVERT(VARCHAR,@ver_LotNumber_hikiate)      + ''' AND ' +
									                  '        データ種別 = ''C''                             AND ' +
									                  '        データ区分 = 4                                 AND ' +
									                  '        年月日 >= ''' + CONVERT(VARCHAR,@var_Nengappi_wk) + ''''
									--営業所単位
									IF @num_ZaikoKanriKubun2_wk = 0
										SET @agstrQuery = @agstrQuery + ' AND 営業所CD = ' + CONVERT(VARCHAR,@num_EigyoshoCode_wk)
										
									--企業単位
									IF @num_ZaikoKanriKubun1_wk = 1
										SET @agstrQuery = @agstrQuery + ' AND 企業CD = ' + CONVERT(VARCHAR,@num_KigyoCode_wk)
									--食材単位
									ELSE
										SET @agstrQuery = @agstrQuery + ' AND (企業CD = 0 OR 企業CD = ' + CONVERT(VARCHAR,@num_KigyoCode_wk) + ') '
							                  
							        SET @agstrQuery = @agstrQuery + ') G_更新 ' +
									                  'ON G_卸在庫入出庫F.仕入先CD = G_更新.仕入先CD ' +
									                  'AND G_卸在庫入出庫F.業者食材CD = G_更新.業者食材CD ' +
									                  'AND G_卸在庫入出庫F.賞味期限 = G_更新.賞味期限 ' +
									                  'AND G_卸在庫入出庫F.ロット番号 = G_更新.ロット番号 ' +
									                  'AND G_卸在庫入出庫F.データ種別 = G_更新.データ種別 ' +
									                  'AND G_卸在庫入出庫F.データ区分 = G_更新.データ区分 ' +
									                  'AND G_卸在庫入出庫F.営業所CD = G_更新.営業所CD ' +
									                  'AND G_卸在庫入出庫F.企業CD = G_更新.企業CD ' +
									                  'AND G_卸在庫入出庫F.年月日 = G_更新.年月日 '
									EXEC(@agstrQuery) 
								END
							ELSE
								BEGIN
									UPDATE
										G_卸在庫入出庫F
									SET
										 数量 = 数量 + @mon_Suryo_hikiate - @mon_ShoriSuryo
										,ﾕｰｻﾞID = @var_UserId_wk
										,更新日付 = LEFT(@var_CreateDate_wk,19)
									WHERE
										仕入先CD = @num_ShiiresakiCode_wk           AND
										業者食材CD = @ver_GyosyaSyokuzaiCode_wk     AND
										賞味期限 = @ver_Shomikigen_hikiate          AND
										ロット番号 = @ver_LotNumber_hikiate         AND
										データ種別 = 'S'                            AND
										データ区分 = 0                              AND
										営業所CD = @num_EigyoshoCode_wk             AND
										企業CD = @num_KigyoCode_wk                  AND
										年月日 = @var_Nengappi_wk
										
									--帳残ファイルを調整数字で更新
									SET @agstrQuery = ''
									SET @agstrQuery = 'UPDATE G_卸在庫入出庫F SET ' +
													  ' 数量 = G_卸在庫入出庫F.数量 - (' + CONVERT(VARCHAR,@mon_Suryo_hikiate) + ') + ' + CONVERT(VARCHAR,@mon_ShoriSuryo) +
									    			  ',ﾕｰｻﾞID = '''  + CONVERT(VARCHAR,@var_UserId_wk) + '''' + 
									                  ',更新日付 = LEFT(''' + CONVERT(VARCHAR,@var_CreateDate_wk) + ''',19) ' + 
									                  'FROM G_卸在庫入出庫F ' +
									                  'INNER JOIN ' +
									                  '    (SELECT TOP 1 * FROM G_卸在庫入出庫F ' +
									                  '    WHERE ' +
									                  '        仕入先CD = ' + CONVERT(VARCHAR,@num_ShiiresakiCode_wk)           + ' AND ' +
									                  '        業者食材CD = ''' + CONVERT(VARCHAR,@ver_GyosyaSyokuzaiCode_wk) + ''' AND ' +
									                  '        賞味期限 = ''' + CONVERT(VARCHAR,@ver_Shomikigen_hikiate)      + ''' AND ' +
									                  '        ロット番号 = ''' + CONVERT(VARCHAR,@ver_LotNumber_hikiate)     + ''' AND ' +
									                  '        データ種別 = ''C''                                                   AND ' +
									                  '        データ区分 = 4                                                       AND ' +
									                  '        年月日 >= ''' + CONVERT(VARCHAR,@var_Nengappi_wk) + ''''
									--営業所単位
									IF @num_ZaikoKanriKubun2_wk = 0
										SET @agstrQuery = @agstrQuery + ' AND 営業所CD = ' + CONVERT(VARCHAR,@num_EigyoshoCode_wk)
										
									--企業単位
									IF @num_ZaikoKanriKubun1_wk = 1
										SET @agstrQuery = @agstrQuery + ' AND 企業CD = ' + CONVERT(VARCHAR,@num_KigyoCode_wk)
									--食材単位
									ELSE
										SET @agstrQuery = @agstrQuery + ' AND (企業CD = 0 OR 企業CD = ' + CONVERT(VARCHAR,@num_KigyoCode_wk) + ') '
							                  
							        SET @agstrQuery = @agstrQuery + ') G_更新 ' +
									                  'ON G_卸在庫入出庫F.仕入先CD = G_更新.仕入先CD ' +
									                  'AND G_卸在庫入出庫F.業者食材CD = G_更新.業者食材CD ' +
									                  'AND G_卸在庫入出庫F.賞味期限 = G_更新.賞味期限 ' +
									                  'AND G_卸在庫入出庫F.ロット番号 = G_更新.ロット番号 ' +
									                  'AND G_卸在庫入出庫F.データ種別 = G_更新.データ種別 ' +
									                  'AND G_卸在庫入出庫F.データ区分 = G_更新.データ区分 ' +
									                  'AND G_卸在庫入出庫F.営業所CD = G_更新.営業所CD ' +
									                  'AND G_卸在庫入出庫F.企業CD = G_更新.企業CD ' +
									                  'AND G_卸在庫入出庫F.年月日 = G_更新.年月日 '
									EXEC(@agstrQuery) 
									
								END
								
							SET @mon_ShoriSuryo = 0
						END
				END
			/**********【返品】***************************************/
			ELSE
				BEGIN
					IF @mon_ShoriSuryo >= @mon_Suryo_hikiate
						BEGIN
							--[G_卸在庫引当F]数量更新
							UPDATE
								G_卸在庫引当F
							SET
								引当数量 = 0
								,ﾕｰｻﾞID = @var_UserId_wk
								,更新日付 = LEFT(@var_CreateDate_wk,19)
							WHERE
								仕入先CD = @num_ShiiresakiCode_wk           AND
								賞味期限 = @ver_Shomikigen_hikiate          AND
								ロット番号 = @ver_LotNumber_hikiate         AND
								企業CD = @num_KigyoCode_wk                  AND
								営業所CD = @num_EigyoshoCode_wk             AND
								企業伝票番号 = @num_KigyoDenpyoNumber_wk    AND
								業者食材CD = @ver_GyosyaSyokuzaiCode_wk     AND
								年月日 = @var_Nengappi_wk
						
							--[G_卸在庫入出庫F]数量更新
							SET @mon_count = 0
							SELECT 
								@mon_count = COUNT(数量)
							FROM 
								G_卸在庫入出庫F
							WHERE
								仕入先CD = @num_ShiiresakiCode_wk           AND
								業者食材CD = @ver_GyosyaSyokuzaiCode_wk     AND
								賞味期限 = @ver_Shomikigen_hikiate          AND
								ロット番号 = @ver_LotNumber_hikiate         AND
								データ種別 = 'N'                            AND
								データ区分 = 2                              AND
								営業所CD = @num_EigyoshoCode_wk             AND
								企業CD = @num_KigyoCode_wk                  AND
								年月日 = @var_Nengappi_wk

							IF @mon_Count = 0
								INSERT INTO G_卸在庫入出庫F( 
									仕入先CD,業者食材CD,賞味期限,ロット番号,データ種別
									,データ区分,営業所CD,企業CD,年月日,数量,ﾕｰｻﾞID,更新日付
							    )VALUES( 
									@num_ShiiresakiCode_wk
								   ,@ver_GyosyaSyokuzaiCode_wk
								   ,@ver_Shomikigen_hikiate
								   ,@ver_LotNumber_hikiate
								   ,'N'
								   ,2
								   ,@num_EigyoshoCode_wk
						           ,@num_KigyoCode_wk
								   ,@var_Nengappi_wk
								   ,@mon_Suryo_hikiate
								   ,@var_UserId_wk
								   ,LEFT(@var_CreateDate_wk,19)
								)
							ELSE
								UPDATE
									G_卸在庫入出庫F
								SET
									 数量 = 数量 + @mon_Suryo_hikiate
									,ﾕｰｻﾞID = @var_UserId_wk
									,更新日付 = LEFT(@var_CreateDate_wk,19)
								WHERE
									仕入先CD = @num_ShiiresakiCode_wk           AND
									業者食材CD = @ver_GyosyaSyokuzaiCode_wk     AND
									賞味期限 = @ver_Shomikigen_hikiate          AND
									ロット番号 = @ver_LotNumber_hikiate         AND
									データ種別 = 'N'                            AND
									データ区分 = 2                              AND
									営業所CD = @num_EigyoshoCode_wk             AND
									企業CD = @num_KigyoCode_wk                  AND
									年月日 = @var_Nengappi_wk
									
							--帳残ファイルを調整数字で更新
							SET @agstrQuery = ''
							SET @agstrQuery = 'UPDATE G_卸在庫入出庫F SET ' +
											  ' 数量 = G_卸在庫入出庫F.数量 - (' + CONVERT(VARCHAR,@mon_Suryo_hikiate) + ')' +
							    			  ',ﾕｰｻﾞID = '''  + CONVERT(VARCHAR,@var_UserId_wk) + '''' + 
							                  ',更新日付 = LEFT(''' + CONVERT(VARCHAR,@var_CreateDate_wk) + ''',19) ' + 
							                  'FROM G_卸在庫入出庫F ' +
							                  'INNER JOIN ' +
							                  '    (SELECT TOP 1 * FROM G_卸在庫入出庫F ' +
							                  '    WHERE ' +
							                  '        仕入先CD = ' + CONVERT(VARCHAR,@num_ShiiresakiCode_wk)           + ' AND ' +
							                  '        業者食材CD = ''' + CONVERT(VARCHAR,@ver_GyosyaSyokuzaiCode_wk) + ''' AND ' +
							                  '        賞味期限 = ''' + CONVERT(VARCHAR,@ver_Shomikigen_hikiate)      + ''' AND ' +
							                  '        ロット番号 = ''' + CONVERT(VARCHAR,@ver_LotNumber_hikiate)     + ''' AND ' +
							                  '        データ種別 = ''C''                                                   AND ' +
							                  '        データ区分 = 4                                                       AND ' +
							                  '        年月日 >= ''' + CONVERT(VARCHAR,@var_Nengappi_wk) + ''''
							--営業所単位
							IF @num_ZaikoKanriKubun2_wk = 0
								SET @agstrQuery = @agstrQuery + ' AND 営業所CD = ' + CONVERT(VARCHAR,@num_EigyoshoCode_wk)
								
							--企業単位
							IF @num_ZaikoKanriKubun1_wk = 1
								SET @agstrQuery = @agstrQuery + ' AND 企業CD = ' + CONVERT(VARCHAR,@num_KigyoCode_wk)
							--食材単位
							ELSE
								SET @agstrQuery = @agstrQuery + ' AND (企業CD = 0 OR 企業CD = ' + CONVERT(VARCHAR,@num_KigyoCode_wk) + ') '
					                  
					        SET @agstrQuery = @agstrQuery + ') G_更新 ' +
							                  'ON G_卸在庫入出庫F.仕入先CD = G_更新.仕入先CD ' +
							                  'AND G_卸在庫入出庫F.業者食材CD = G_更新.業者食材CD ' +
							                  'AND G_卸在庫入出庫F.賞味期限 = G_更新.賞味期限 ' +
							                  'AND G_卸在庫入出庫F.ロット番号 = G_更新.ロット番号 ' +
							                  'AND G_卸在庫入出庫F.データ種別 = G_更新.データ種別 ' +
							                  'AND G_卸在庫入出庫F.データ区分 = G_更新.データ区分 ' +
							                  'AND G_卸在庫入出庫F.営業所CD = G_更新.営業所CD ' +
							                  'AND G_卸在庫入出庫F.企業CD = G_更新.企業CD ' +
							                  'AND G_卸在庫入出庫F.年月日 = G_更新.年月日 '
							EXEC(@agstrQuery) 
									
							SET @mon_ShoriSuryo = @mon_ShoriSuryo - @mon_Suryo_hikiate
						END
					ELSE
						BEGIN
							--[G_卸在庫引当F]数量更新
							UPDATE
								G_卸在庫引当F
							SET
								引当数量 = 引当数量 - @mon_Suryo_wk
								,ﾕｰｻﾞID = @var_UserId_wk
								,更新日付 = LEFT(@var_CreateDate_wk,19)
							WHERE
								仕入先CD = @num_ShiiresakiCode_wk           AND
								賞味期限 = @ver_Shomikigen_hikiate          AND
								ロット番号 = @ver_LotNumber_hikiate         AND
								企業CD = @num_KigyoCode_wk                  AND
								営業所CD = @num_EigyoshoCode_wk             AND
								企業伝票番号 = @num_KigyoDenpyoNumber_wk    AND
								業者食材CD = @ver_GyosyaSyokuzaiCode_wk     AND
								年月日 = @var_Nengappi_wk
								
							--[G_卸在庫入出庫F]数量更新
							SET @mon_count = 0
							SELECT 
								@mon_count = COUNT(数量)
							FROM 
								G_卸在庫入出庫F
							WHERE
								仕入先CD = @num_ShiiresakiCode_wk           AND
								業者食材CD = @ver_GyosyaSyokuzaiCode_wk     AND
								賞味期限 = @ver_Shomikigen_hikiate          AND
								ロット番号 = @ver_LotNumber_hikiate         AND
								データ種別 = 'N'                            AND
								データ区分 = 2                              AND
								営業所CD = @num_EigyoshoCode_wk             AND
								企業CD = @num_KigyoCode_wk                  AND
								年月日 = @var_Nengappi_wk

							IF @mon_Count = 0
								INSERT INTO G_卸在庫入出庫F( 
									仕入先CD,業者食材CD,賞味期限,ロット番号,データ種別
									,データ区分,営業所CD,企業CD,年月日,数量,ﾕｰｻﾞID,更新日付
							    )VALUES( 
									@num_ShiiresakiCode_wk
								   ,@ver_GyosyaSyokuzaiCode_wk
								   ,@ver_Shomikigen_hikiate
								   ,@ver_LotNumber_hikiate
								   ,'N'
								   ,2
								   ,@num_EigyoshoCode_wk
						           ,@num_KigyoCode_wk
								   ,@var_Nengappi_wk
								   ,@mon_Suryo_wk
								   ,@var_UserId_wk
								   ,LEFT(@var_CreateDate_wk,19)
								)
							ELSE
								UPDATE
									G_卸在庫入出庫F
								SET
									 数量 = 数量 + @mon_Suryo_wk
									,ﾕｰｻﾞID = @var_UserId_wk
									,更新日付 = LEFT(@var_CreateDate_wk,19)
								WHERE
									仕入先CD = @num_ShiiresakiCode_wk           AND
									業者食材CD = @ver_GyosyaSyokuzaiCode_wk     AND
									賞味期限 = @ver_Shomikigen_hikiate          AND
									ロット番号 = @ver_LotNumber_hikiate         AND
									データ種別 = 'N'                            AND
									データ区分 = 2                              AND
									営業所CD = @num_EigyoshoCode_wk             AND
									企業CD = @num_KigyoCode_wk                  AND
									年月日 = @var_Nengappi_wk
									
							--帳残ファイルを調整数字で更新
							SET @agstrQuery = ''
							SET @agstrQuery = 'UPDATE G_卸在庫入出庫F SET ' +
											  ' 数量 = G_卸在庫入出庫F.数量 - (' + CONVERT(VARCHAR,@mon_Suryo_wk) + ')' +
							    			  ',ﾕｰｻﾞID = '''  + CONVERT(VARCHAR,@var_UserId_wk) + '''' + 
							                  ',更新日付 = LEFT(''' + CONVERT(VARCHAR,@var_CreateDate_wk) + ''',19) ' + 
							                  'FROM G_卸在庫入出庫F ' +
							                  'INNER JOIN ' +
							                  '    (SELECT TOP 1 * FROM G_卸在庫入出庫F ' +
							                  '    WHERE ' +
							                  '        仕入先CD = ' + CONVERT(VARCHAR,@num_ShiiresakiCode_wk)           + ' AND ' +
							                  '        業者食材CD = ''' + CONVERT(VARCHAR,@ver_GyosyaSyokuzaiCode_wk) + ''' AND ' +
							                  '        賞味期限 = ''' + CONVERT(VARCHAR,@ver_Shomikigen_hikiate)      + ''' AND ' +
							                  '        ロット番号 = ''' + CONVERT(VARCHAR,@ver_LotNumber_hikiate)     + ''' AND ' +
							                  '        データ種別 = ''C''                                                   AND ' +
							                  '        データ区分 = 4                                                       AND ' +
							                  '        年月日 >= ''' + CONVERT(VARCHAR,@var_Nengappi_wk) + ''''
							--営業所単位
							IF @num_ZaikoKanriKubun2_wk = 0
								SET @agstrQuery = @agstrQuery + ' AND 営業所CD = ' + CONVERT(VARCHAR,@num_EigyoshoCode_wk)
								
							--企業単位
							IF @num_ZaikoKanriKubun1_wk = 1
								SET @agstrQuery = @agstrQuery + ' AND 企業CD = ' + CONVERT(VARCHAR,@num_KigyoCode_wk)
							--食材単位
							ELSE
								SET @agstrQuery = @agstrQuery + ' AND (企業CD = 0 OR 企業CD = ' + CONVERT(VARCHAR,@num_KigyoCode_wk) + ') '
					                  
					        SET @agstrQuery = @agstrQuery + ') G_更新 ' +
							                  'ON G_卸在庫入出庫F.仕入先CD = G_更新.仕入先CD ' +
							                  'AND G_卸在庫入出庫F.業者食材CD = G_更新.業者食材CD ' +
							                  'AND G_卸在庫入出庫F.賞味期限 = G_更新.賞味期限 ' +
							                  'AND G_卸在庫入出庫F.ロット番号 = G_更新.ロット番号 ' +
							                  'AND G_卸在庫入出庫F.データ種別 = G_更新.データ種別 ' +
							                  'AND G_卸在庫入出庫F.データ区分 = G_更新.データ区分 ' +
							                  'AND G_卸在庫入出庫F.営業所CD = G_更新.営業所CD ' +
							                  'AND G_卸在庫入出庫F.企業CD = G_更新.企業CD ' +
							                  'AND G_卸在庫入出庫F.年月日 = G_更新.年月日 '
							EXEC(@agstrQuery) 
							
							SET @mon_ShoriSuryo = @mon_ShoriSuryo - @mon_Suryo_hikiate
						END
				END
			
				SET @ver_Shomikigen_end = @ver_Shomikigen_hikiate
				SET @ver_LotNumber_end = @ver_LotNumber_hikiate
				
		--●②[G_卸在庫引当F]次レコードの読み込み●
		FETCH NEXT FROM csrOroshiZaikoHikiate INTO
			 @ver_LotNumber_hikiate,@ver_Shomikigen_hikiate,@mon_Suryo_hikiate,@num_SuryoFlag_hikiate
		END   --END[1]

		--◆②[G_卸在庫引当F]カーソルを閉じる◆
		CLOSE csrOroshiZaikoHikiate

		--◆②[G_卸在庫引当F]カーソルを削除◆
		DEALLOCATE csrOroshiZaikoHikiate
		
		 --処理残あり
		IF @mon_ShoriSuryo <> 0
			BEGIN
				 /**********【返品】***************************************/
				IF @mon_ShoriSuryo > 0
					BEGIN
						--[G_卸在庫引当F]数量更新
						UPDATE
							G_卸在庫引当F
						SET
							引当数量 = -@mon_ShoriSuryo
							,ﾕｰｻﾞID = @var_UserId_wk
							,更新日付 = LEFT(@var_CreateDate_wk,19)
						WHERE
							仕入先CD = @num_ShiiresakiCode_wk           AND
							賞味期限 = @ver_Shomikigen_hikiate          AND
							ロット番号 = @ver_LotNumber_hikiate         AND
							企業CD = @num_KigyoCode_wk                  AND
							営業所CD = @num_EigyoshoCode_wk             AND
							企業伝票番号 = @num_KigyoDenpyoNumber_wk    AND
							業者食材CD = @ver_GyosyaSyokuzaiCode_wk     AND
							年月日 = @var_Nengappi_wk
							
						UPDATE
							G_卸在庫入出庫F
						SET
							 数量 = 数量 + @mon_ShoriSuryo
							,ﾕｰｻﾞID = @var_UserId_wk
							,更新日付 = LEFT(@var_CreateDate_wk,19)
						WHERE
							仕入先CD = @num_ShiiresakiCode_wk           AND
							業者食材CD = @ver_GyosyaSyokuzaiCode_wk     AND
							賞味期限 = @ver_Shomikigen_end              AND
							ロット番号 = @ver_LotNumber_end             AND
							データ種別 = 'N'                            AND
							データ区分 = 2                              AND
							営業所CD = @num_EigyoshoCode_wk             AND
							企業CD = @num_KigyoCode_wk                  AND
							年月日 = @var_Nengappi_wk
							
						--帳残ファイルを調整数字で更新
						SET @agstrQuery = ''
						SET @agstrQuery = 'UPDATE G_卸在庫入出庫F SET ' +
										  ' 数量 = G_卸在庫入出庫F.数量 - (' + CONVERT(VARCHAR,@mon_ShoriSuryo) + ')' +
						    			  ',ﾕｰｻﾞID = '''  + CONVERT(VARCHAR,@var_UserId_wk) + '''' + 
						                  ',更新日付 = LEFT(''' + CONVERT(VARCHAR,@var_CreateDate_wk) + ''',19) ' + 
						                  'FROM G_卸在庫入出庫F ' +
						                  'INNER JOIN ' +
						                  '    (SELECT TOP 1 * FROM G_卸在庫入出庫F ' +
						                  '    WHERE ' +
						                  '        仕入先CD = ' + CONVERT(VARCHAR,@num_ShiiresakiCode_wk)           + ' AND ' +
						                  '        業者食材CD = ''' + CONVERT(VARCHAR,@ver_GyosyaSyokuzaiCode_wk) + ''' AND ' +
						                  '        賞味期限 = ''' + CONVERT(VARCHAR,@ver_Shomikigen_hikiate)      + ''' AND ' +
						                  '        ロット番号 = ''' + CONVERT(VARCHAR,@ver_LotNumber_hikiate)     + ''' AND ' +
						                  '        データ種別 = ''C''                                                   AND ' +
						                  '        データ区分 = 4                                                       AND ' +
						                  '        年月日 >= ''' + CONVERT(VARCHAR,@var_Nengappi_wk) + ''''
						--営業所単位
						IF @num_ZaikoKanriKubun2_wk = 0
							SET @agstrQuery = @agstrQuery + ' AND 営業所CD = ' + CONVERT(VARCHAR,@num_EigyoshoCode_wk)
							
						--企業単位
						IF @num_ZaikoKanriKubun1_wk = 1
							SET @agstrQuery = @agstrQuery + ' AND 企業CD = ' + CONVERT(VARCHAR,@num_KigyoCode_wk)
						--食材単位
						ELSE
							SET @agstrQuery = @agstrQuery + ' AND (企業CD = 0 OR 企業CD = ' + CONVERT(VARCHAR,@num_KigyoCode_wk) + ') '
				                  
				        SET @agstrQuery = @agstrQuery + ') G_更新 ' +
						                  'ON G_卸在庫入出庫F.仕入先CD = G_更新.仕入先CD ' +
						                  'AND G_卸在庫入出庫F.業者食材CD = G_更新.業者食材CD ' +
						                  'AND G_卸在庫入出庫F.賞味期限 = G_更新.賞味期限 ' +
						                  'AND G_卸在庫入出庫F.ロット番号 = G_更新.ロット番号 ' +
						                  'AND G_卸在庫入出庫F.データ種別 = G_更新.データ種別 ' +
						                  'AND G_卸在庫入出庫F.データ区分 = G_更新.データ区分 ' +
						                  'AND G_卸在庫入出庫F.営業所CD = G_更新.営業所CD ' +
						                  'AND G_卸在庫入出庫F.企業CD = G_更新.企業CD ' +
						                  'AND G_卸在庫入出庫F.年月日 = G_更新.年月日 '
						EXEC(@agstrQuery) 
					END
				ELSE
					UPDATE
						G_卸在庫入出庫F
					SET
						 数量 = 数量 - @mon_ShoriSuryo
						,ﾕｰｻﾞID = @var_UserId_wk
						,更新日付 = LEFT(@var_CreateDate_wk,19)
					WHERE
						仕入先CD = @num_ShiiresakiCode_wk           AND
						業者食材CD = @ver_GyosyaSyokuzaiCode_wk     AND
						賞味期限 = @ver_Shomikigen_end              AND
						ロット番号 = @ver_LotNumber_end             AND
						データ種別 = 'N'                            AND
						データ区分 = 2                              AND
						営業所CD = @num_EigyoshoCode_wk             AND
						企業CD = @num_KigyoCode_wk                  AND
						年月日 = @var_Nengappi_wk
					
					--帳残ファイルを調整数字で更新
					SET @agstrQuery = ''
					SET @agstrQuery = 'UPDATE G_卸在庫入出庫F SET ' +
									  ' 数量 = G_卸在庫入出庫F.数量 + ' + CONVERT(VARCHAR,@mon_ShoriSuryo) +
					    			  ',ﾕｰｻﾞID = '''  + CONVERT(VARCHAR,@var_UserId_wk) + '''' + 
					                  ',更新日付 = LEFT(''' + CONVERT(VARCHAR,@var_CreateDate_wk) + ''',19) ' + 
					                  'FROM G_卸在庫入出庫F ' +
					                  'INNER JOIN ' +
					                  '    (SELECT TOP 1 * FROM G_卸在庫入出庫F ' +
					                  '    WHERE ' +
					                  '        仕入先CD = ' + CONVERT(VARCHAR,@num_ShiiresakiCode_wk)           + ' AND ' +
					                  '        業者食材CD = ''' + CONVERT(VARCHAR,@ver_GyosyaSyokuzaiCode_wk) + ''' AND ' +
					                  '        賞味期限 = ''' + CONVERT(VARCHAR,@ver_Shomikigen_hikiate)      + ''' AND ' +
					                  '        ロット番号 = ''' + CONVERT(VARCHAR,@ver_LotNumber_hikiate)     + ''' AND ' +
					                  '        データ種別 = ''C''                                                   AND ' +
					                  '        データ区分 = 4                                                       AND ' +
					                  '        年月日 >= ''' + CONVERT(VARCHAR,@var_Nengappi_wk) + ''''
					--営業所単位
					IF @num_ZaikoKanriKubun2_wk = 0
						SET @agstrQuery = @agstrQuery + ' AND 営業所CD = ' + CONVERT(VARCHAR,@num_EigyoshoCode_wk)
						
					--企業単位
					IF @num_ZaikoKanriKubun1_wk = 1
						SET @agstrQuery = @agstrQuery + ' AND 企業CD = ' + CONVERT(VARCHAR,@num_KigyoCode_wk)
					--食材単位
					ELSE
						SET @agstrQuery = @agstrQuery + ' AND (企業CD = 0 OR 企業CD = ' + CONVERT(VARCHAR,@num_KigyoCode_wk) + ') '
			                  
			        SET @agstrQuery = @agstrQuery + ') G_更新 ' +
					                  'ON G_卸在庫入出庫F.仕入先CD = G_更新.仕入先CD ' +
					                  'AND G_卸在庫入出庫F.業者食材CD = G_更新.業者食材CD ' +
					                  'AND G_卸在庫入出庫F.賞味期限 = G_更新.賞味期限 ' +
					                  'AND G_卸在庫入出庫F.ロット番号 = G_更新.ロット番号 ' +
					                  'AND G_卸在庫入出庫F.データ種別 = G_更新.データ種別 ' +
					                  'AND G_卸在庫入出庫F.データ区分 = G_更新.データ区分 ' +
					                  'AND G_卸在庫入出庫F.営業所CD = G_更新.営業所CD ' +
					                  'AND G_卸在庫入出庫F.企業CD = G_更新.企業CD ' +
					                  'AND G_卸在庫入出庫F.年月日 = G_更新.年月日 '
					EXEC(@agstrQuery) 
			END

	END --●●●●●●●●↑伝票更新の場合⇒数量更新↑●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●●
	ELSE
	BEGIN --●●●●●●●●↓伝票更新ではない場合⇒在庫より引当↓●●●●●●●●●●●●●●●●●●●●●●●●●●●

		--既に同伝票の引当Fがあったが、追加数量があった場合、処理数量を調整
		IF  @mon_Count_hikiate <> 0 
			BEGIN
				--***出荷
				IF @num_DataKubun_wk = 0
					BEGIN
						SET @mon_Suryo_wk = @mon_Suryo_wk - @mon_Suryo_hikiate_all
						IF @mon_Suryo_wk < 0
							BEGIN
								SET @num_DataKubun_wk = 2
								SET @mon_Suryo_wk = -@mon_Suryo_wk
							END
					END
				--***返品
				ELSE
					BEGIN
						SET @mon_Suryo_wk = @mon_Suryo_wk + @mon_Suryo_hikiate_all
						IF @mon_Suryo_wk < 0
							BEGIN
								SET @num_DataKubun_wk = 0
								SET @mon_Suryo_wk = -@mon_Suryo_wk
							END
					END
			END

		SET @agstrQuery = ''
		SET @agstrQuery = 'SELECT' +
						  ' G_卸在庫F.ロット番号,G_卸在庫F.賞味期限,G_卸在庫F.理論残,G_卸在庫F.仕入先CD' + 
		    			  ',G_卸在庫F.業者食材CD,G_卸在庫F.営業所CD,G_卸在庫F.企業CD' + 
		                  ',CASE WHEN G_卸在庫F.理論残>0 THEN 0 ELSE 1 END 数量ﾏｲﾅｽﾌﾗｸﾞ' +
						  ',CASE WHEN G_卸在庫F.理論残=0 THEN 1 ELSE 0 END 数量ｾﾞﾛﾌﾗｸﾞ ' + 
		                  'FROM G_卸在庫F ' +
		                  'WHERE G_卸在庫F.仕入先CD = ' + CONVERT(VARCHAR,@num_ShiiresakiCode_wk) + 
		                  ' AND G_卸在庫F.業者食材CD = ''' + CONVERT(VARCHAR,@ver_GyosyaSyokuzaiCode_wk) + '''' +
		                  ' AND G_卸在庫F.賞味期限>=CONVERT(char,DATEADD(day,' + CONVERT(VARCHAR,@num_SyukkaKanoKigen_wk) + ',''' + CONVERT(VARCHAR,@var_Nengappi_wk) + '''),111)'
		--営業所単位
		IF @num_ZaikoKanriKubun2_wk = 0
			SET @agstrQuery = @agstrQuery + ' AND G_卸在庫F.営業所CD = ' + CONVERT(VARCHAR,@num_EigyoshoCode_wk)
		
		--企業単位
		IF @num_ZaikoKanriKubun1_wk = 1
			SET @agstrQuery = @agstrQuery + ' AND G_卸在庫F.企業CD = ' + CONVERT(VARCHAR,@num_KigyoCode_wk)
		--食材単位
		ELSE
			SET @agstrQuery = @agstrQuery + ' AND (G_卸在庫F.企業CD = 0 OR G_卸在庫F.企業CD = ' + CONVERT(VARCHAR,@num_KigyoCode_wk) + ')'
		
		--***出荷
		IF @num_DataKubun_wk = 0 
			SET @agstrQuery = @agstrQuery + ' ORDER BY 数量ｾﾞﾛﾌﾗｸﾞ,数量ﾏｲﾅｽﾌﾗｸﾞ     ,賞味期限,理論残 DESC, 最古入庫日'
		--***返品
		ELSE
			SET @agstrQuery = @agstrQuery + ' ORDER BY 数量ｾﾞﾛﾌﾗｸﾞ,数量ﾏｲﾅｽﾌﾗｸﾞ DESC,賞味期限,理論残     , 最古入庫日'

		--◆◆◆②[G_卸在庫F]カーソル定義◆◆◆
		exec('DECLARE csrOroshiZaiko CURSOR FOR ' + @agstrQuery)

		--◆②[G_卸在庫F]カーソルのオープン◆
		OPEN csrOroshiZaiko
		FETCH NEXT FROM csrOroshiZaiko INTO
			 @ver_LotNumber,@ver_Shomikigen,@mon_Rironzan,@num_ShiiresakiCode
			 ,@ver_GyosyaSyokuzaiCode,@num_EigyoshoCode,@num_KigyoCode,@num_SuryoFlag,@num_SuryoZeroFlag

		--●②取得数が0の場合エラー
		--IF @@FETCH_STATUS = -1 RETURN 200
		IF @@FETCH_STATUS = -1 
			SET @errcd_gyo = @errcd_gyo + CONVERT(VARCHAR,@num_GyoNumber_wk)
		ELSE
			BEGIN ---BIGIN[[G_卸在庫F]データあり]
			
				--処理数量のセット
				SET @mon_ShoriSuryo = @mon_Suryo_wk
				
				--●②取得レコード数分繰り返す●
				WHILE @@FETCH_STATUS <> -1
				BEGIN
					IF @mon_ShoriSuryo <> 0
						BEGIN --BIGIN[3]
							--[G_卸在庫引当F]レコード数を取得
							SET @mon_Count_hikiate = 0
							SELECT 
								@mon_Count_hikiate = COUNT(*)
							FROM 
								G_卸在庫引当F
							WHERE
								仕入先CD = @num_ShiiresakiCode_wk           AND
								賞味期限 = @ver_Shomikigen                  AND
								ロット番号 = @ver_LotNumber                 AND
								企業CD = @num_KigyoCode_wk                  AND
								営業所CD = @num_EigyoshoCode_wk             AND
								企業伝票番号 = @num_KigyoDenpyoNumber_wk    AND
								業者食材CD = @ver_GyosyaSyokuzaiCode_wk     AND
								年月日 = @var_Nengappi_wk
									
							/**********【出荷】***************************************/
							IF @num_DataKubun_wk = 0 
								BEGIN --BIGIN[3']
									--[G_卸在庫入出庫F]レコード数を取得
									SET @mon_Count_nyushukko = 0
									SELECT 
										@mon_Count_nyushukko = COUNT(*)
									FROM 
										G_卸在庫入出庫F
									WHERE
										仕入先CD = @num_ShiiresakiCode_wk        AND
										業者食材CD = @ver_GyosyaSyokuzaiCode_wk  AND
										賞味期限 = @ver_Shomikigen               AND
										ロット番号 = @ver_LotNumber              AND
										データ種別 = 'S'                         AND
										データ区分 = 0                           AND
										営業所CD = @num_EigyoshoCode_wk          AND
										企業CD = @num_KigyoCode_wk               AND
										年月日 = @var_Nengappi_wk
								
									IF @mon_ShoriSuryo >= @mon_Rironzan
										BEGIN
											IF @mon_Rironzan > 0
												BEGIN
													IF @mon_Count_hikiate = 0
														BEGIN
															INSERT INTO G_卸在庫引当F( 
																仕入先CD,業者食材CD,賞味期限,ロット番号,営業所CD,企業CD,店舗CD
																,企業伝票番号,年月日,引当数量,ﾕｰｻﾞID,更新日付
														    )VALUES( 
																@num_ShiiresakiCode_wk
															   ,@ver_GyosyaSyokuzaiCode_wk
															   ,@ver_Shomikigen
															   ,@ver_LotNumber
															   ,@num_EigyoshoCode_wk
													           ,@num_KigyoCode_wk
															   ,@num_TenpoCode_wk
															   ,@num_KigyoDenpyoNumber_wk
															   ,@var_Nengappi_wk
															   ,@mon_Rironzan
															   ,@var_UserId_wk
															   ,LEFT(@var_CreateDate_wk,19)
															)
														END
													ELSE
														BEGIN
															UPDATE
																G_卸在庫引当F
															SET
																 引当数量 = 引当数量 + @mon_Rironzan
																,ﾕｰｻﾞID = @var_UserId_wk
																,更新日付 = LEFT(@var_CreateDate_wk,19)
															WHERE
																仕入先CD = @num_ShiiresakiCode_wk           AND
																賞味期限 = @ver_Shomikigen                  AND
																ロット番号 = @ver_LotNumber                 AND
																企業CD = @num_KigyoCode_wk                  AND
																営業所CD = @num_EigyoshoCode_wk             AND
																企業伝票番号 = @num_KigyoDenpyoNumber_wk    AND
																業者食材CD = @ver_GyosyaSyokuzaiCode_wk     AND
																年月日 = @var_Nengappi_wk
														END
														
													IF @mon_Count_nyushukko = 0
														BEGIN
															--[G_卸在庫入出庫F]登録
															INSERT INTO G_卸在庫入出庫F( 
																仕入先CD,業者食材CD,賞味期限,ロット番号,データ種別
																,データ区分,営業所CD,企業CD,年月日,数量,ﾕｰｻﾞID,更新日付
														    )VALUES( 
																@num_ShiiresakiCode_wk
															   ,@ver_GyosyaSyokuzaiCode_wk
															   ,@ver_Shomikigen
															   ,@ver_LotNumber
															   ,'S'
															   ,0
															   ,@num_EigyoshoCode_wk
													           ,@num_KigyoCode_wk
															   ,@var_Nengappi_wk
															   ,-@mon_Rironzan
															   ,@var_UserId_wk
															   ,LEFT(@var_CreateDate_wk,19)
															)
														END
													ELSE
														BEGIN
															UPDATE
																G_卸在庫入出庫F
															SET
																 数量 = 数量 - @mon_Rironzan
																,ﾕｰｻﾞID = @var_UserId_wk
																,更新日付 = LEFT(@var_CreateDate_wk,19)
															WHERE
																仕入先CD = @num_ShiiresakiCode_wk        AND
																業者食材CD = @ver_GyosyaSyokuzaiCode_wk  AND
																賞味期限 = @ver_Shomikigen               AND
																ロット番号 = @ver_LotNumber              AND
																データ種別 = 'S'                         AND
																データ区分 = 0                           AND
																営業所CD = @num_EigyoshoCode_wk          AND
																企業CD = @num_KigyoCode_wk               AND
																年月日 = @var_Nengappi_wk
														END
														
													--帳残ファイルを調整数字で更新
													SET @agstrQuery = ''
													SET @agstrQuery = 'UPDATE G_卸在庫入出庫F SET ' +
																	  ' 数量 = G_卸在庫入出庫F.数量 + ' + CONVERT(VARCHAR,@mon_Rironzan) +
													    			  ',ﾕｰｻﾞID = '''  + CONVERT(VARCHAR,@var_UserId_wk) + '''' + 
													                  ',更新日付 = LEFT(''' + CONVERT(VARCHAR,@var_CreateDate_wk) + ''',19) ' + 
													                  'FROM G_卸在庫入出庫F ' +
													                  'INNER JOIN ' +
													                  '    (SELECT TOP 1 * FROM G_卸在庫入出庫F ' +
													                  '    WHERE ' +
													                  '        仕入先CD = ' + CONVERT(VARCHAR,@num_ShiiresakiCode_wk)           + ' AND ' +
													                  '        業者食材CD = ''' + CONVERT(VARCHAR,@ver_GyosyaSyokuzaiCode_wk) + ''' AND ' +
													                  '        賞味期限 = ''' + CONVERT(VARCHAR,@ver_Shomikigen)              + ''' AND ' +
													                  '        ロット番号 = ''' + CONVERT(VARCHAR,@ver_LotNumber)             + ''' AND ' +
													                  '        データ種別 = ''C''                                                   AND ' +
													                  '        データ区分 = 4                                                       AND ' +
													                  '        年月日 >= ''' + CONVERT(VARCHAR,@var_Nengappi_wk) + ''''
													--営業所単位
													IF @num_ZaikoKanriKubun2_wk = 0
														SET @agstrQuery = @agstrQuery + ' AND 営業所CD = ' + CONVERT(VARCHAR,@num_EigyoshoCode_wk)
														
													--企業単位
													IF @num_ZaikoKanriKubun1_wk = 1
														SET @agstrQuery = @agstrQuery + ' AND 企業CD = ' + CONVERT(VARCHAR,@num_KigyoCode_wk)
													--食材単位
													ELSE
														SET @agstrQuery = @agstrQuery + ' AND (企業CD = 0 OR 企業CD = ' + CONVERT(VARCHAR,@num_KigyoCode_wk) + ') '
											                  
											        SET @agstrQuery = @agstrQuery + ') G_更新 ' +
													                  'ON G_卸在庫入出庫F.仕入先CD = G_更新.仕入先CD ' +
													                  'AND G_卸在庫入出庫F.業者食材CD = G_更新.業者食材CD ' +
													                  'AND G_卸在庫入出庫F.賞味期限 = G_更新.賞味期限 ' +
													                  'AND G_卸在庫入出庫F.ロット番号 = G_更新.ロット番号 ' +
													                  'AND G_卸在庫入出庫F.データ種別 = G_更新.データ種別 ' +
													                  'AND G_卸在庫入出庫F.データ区分 = G_更新.データ区分 ' +
													                  'AND G_卸在庫入出庫F.営業所CD = G_更新.営業所CD ' +
													                  'AND G_卸在庫入出庫F.企業CD = G_更新.企業CD ' +
													                  'AND G_卸在庫入出庫F.年月日 = G_更新.年月日 '
													EXEC(@agstrQuery) 
													
													SET @mon_ShoriSuryo = @mon_ShoriSuryo - @mon_Rironzan
												END
											ELSE
												BEGIN
													IF @mon_Count_hikiate = 0
														BEGIN
															INSERT INTO G_卸在庫引当F( 
																仕入先CD,業者食材CD,賞味期限,ロット番号,営業所CD,企業CD,店舗CD
																,企業伝票番号,年月日,引当数量,ﾕｰｻﾞID,更新日付
														    )VALUES( 
																@num_ShiiresakiCode_wk
															   ,@ver_GyosyaSyokuzaiCode_wk
															   ,@ver_Shomikigen
															   ,@ver_LotNumber
															   ,@num_EigyoshoCode_wk
													           ,@num_KigyoCode_wk
															   ,@num_TenpoCode_wk
															   ,@num_KigyoDenpyoNumber_wk
															   ,@var_Nengappi_wk
															   ,@mon_ShoriSuryo
															   ,@var_UserId_wk
															   ,LEFT(@var_CreateDate_wk,19)
															)
														END
													ELSE
														BEGIN
															UPDATE
																G_卸在庫引当F
															SET
																 引当数量 = 引当数量 + @mon_ShoriSuryo
																,ﾕｰｻﾞID = @var_UserId_wk
																,更新日付 = LEFT(@var_CreateDate_wk,19)
															WHERE
																仕入先CD = @num_ShiiresakiCode_wk           AND
																賞味期限 = @ver_Shomikigen                  AND
																ロット番号 = @ver_LotNumber                 AND
																企業CD = @num_KigyoCode_wk                  AND
																営業所CD = @num_EigyoshoCode_wk             AND
																企業伝票番号 = @num_KigyoDenpyoNumber_wk    AND
																業者食材CD = @ver_GyosyaSyokuzaiCode_wk     AND
																年月日 = @var_Nengappi_wk
														END
														
													IF @mon_Count_nyushukko = 0
														BEGIN
															--[G_卸在庫入出庫F]登録
															INSERT INTO G_卸在庫入出庫F( 
																仕入先CD,業者食材CD,賞味期限,ロット番号,データ種別
																,データ区分,営業所CD,企業CD,年月日,数量,ﾕｰｻﾞID,更新日付
														    )VALUES( 
																@num_ShiiresakiCode_wk
															   ,@ver_GyosyaSyokuzaiCode_wk
															   ,@ver_Shomikigen
															   ,@ver_LotNumber
															   ,'S'
															   ,0
															   ,@num_EigyoshoCode_wk
													           ,@num_KigyoCode_wk
															   ,@var_Nengappi_wk
															   ,-@mon_ShoriSuryo
															   ,@var_UserId_wk
															   ,LEFT(@var_CreateDate_wk,19)
															)
														END
													ELSE
														BEGIN
															UPDATE
																G_卸在庫入出庫F
															SET
																 数量 = 数量 - @mon_ShoriSuryo
																,ﾕｰｻﾞID = @var_UserId_wk
																,更新日付 = LEFT(@var_CreateDate_wk,19)
															WHERE
																仕入先CD = @num_ShiiresakiCode_wk        AND
																業者食材CD = @ver_GyosyaSyokuzaiCode_wk  AND
																賞味期限 = @ver_Shomikigen               AND
																ロット番号 = @ver_LotNumber              AND
																データ種別 = 'S'                         AND
																データ区分 = 0                           AND
																営業所CD = @num_EigyoshoCode_wk          AND
																企業CD = @num_KigyoCode_wk               AND
																年月日 = @var_Nengappi_wk
														END
														
													--帳残ファイルを調整数字で更新
													SET @agstrQuery = ''
													SET @agstrQuery = 'UPDATE G_卸在庫入出庫F SET ' +
																	  ' 数量 = G_卸在庫入出庫F.数量 + ' + CONVERT(VARCHAR,@mon_ShoriSuryo) +
													    			  ',ﾕｰｻﾞID = '''  + CONVERT(VARCHAR,@var_UserId_wk) + '''' + 
													                  ',更新日付 = LEFT(''' + CONVERT(VARCHAR,@var_CreateDate_wk) + ''',19) ' + 
													                  'FROM G_卸在庫入出庫F ' +
													                  'INNER JOIN ' +
													                  '    (SELECT TOP 1 * FROM G_卸在庫入出庫F ' +
													                  '    WHERE ' +
													                  '        仕入先CD = ' + CONVERT(VARCHAR,@num_ShiiresakiCode_wk)           + ' AND ' +
													                  '        業者食材CD = ''' + CONVERT(VARCHAR,@ver_GyosyaSyokuzaiCode_wk) + ''' AND ' +
													                  '        賞味期限 = ''' + CONVERT(VARCHAR,@ver_Shomikigen)              + ''' AND ' +
													                  '        ロット番号 = ''' + CONVERT(VARCHAR,@ver_LotNumber)             + ''' AND ' +
													                  '        データ種別 = ''C''                                                   AND ' +
													                  '        データ区分 = 4                                                       AND ' +
													                  '        年月日 >= ''' + CONVERT(VARCHAR,@var_Nengappi_wk) + ''''
													--営業所単位
													IF @num_ZaikoKanriKubun2_wk = 0
														SET @agstrQuery = @agstrQuery + ' AND 営業所CD = ' + CONVERT(VARCHAR,@num_EigyoshoCode_wk)
														
													--企業単位
													IF @num_ZaikoKanriKubun1_wk = 1
														SET @agstrQuery = @agstrQuery + ' AND 企業CD = ' + CONVERT(VARCHAR,@num_KigyoCode_wk)
													--食材単位
													ELSE
														SET @agstrQuery = @agstrQuery + ' AND (企業CD = 0 OR 企業CD = ' + CONVERT(VARCHAR,@num_KigyoCode_wk) + ') '
											                  
											        SET @agstrQuery = @agstrQuery + ') G_更新 ' +
													                  'ON G_卸在庫入出庫F.仕入先CD = G_更新.仕入先CD ' +
													                  'AND G_卸在庫入出庫F.業者食材CD = G_更新.業者食材CD ' +
													                  'AND G_卸在庫入出庫F.賞味期限 = G_更新.賞味期限 ' +
													                  'AND G_卸在庫入出庫F.ロット番号 = G_更新.ロット番号 ' +
													                  'AND G_卸在庫入出庫F.データ種別 = G_更新.データ種別 ' +
													                  'AND G_卸在庫入出庫F.データ区分 = G_更新.データ区分 ' +
													                  'AND G_卸在庫入出庫F.営業所CD = G_更新.営業所CD ' +
													                  'AND G_卸在庫入出庫F.企業CD = G_更新.企業CD ' +
													                  'AND G_卸在庫入出庫F.年月日 = G_更新.年月日 '
													EXEC(@agstrQuery) 
													
													SET @mon_ShoriSuryo = 0
												END
										END
										
									ELSE
										BEGIN
											IF @mon_Count_hikiate = 0
												BEGIN
													INSERT INTO G_卸在庫引当F( 
														仕入先CD,業者食材CD,賞味期限,ロット番号,営業所CD,企業CD,店舗CD
														,企業伝票番号,年月日,引当数量,ﾕｰｻﾞID,更新日付
												    )VALUES( 
														@num_ShiiresakiCode_wk
													   ,@ver_GyosyaSyokuzaiCode_wk
													   ,@ver_Shomikigen
													   ,@ver_LotNumber
													   ,@num_EigyoshoCode_wk
											           ,@num_KigyoCode_wk
													   ,@num_TenpoCode_wk
													   ,@num_KigyoDenpyoNumber_wk
													   ,@var_Nengappi_wk
													   ,@mon_ShoriSuryo
													   ,@var_UserId_wk
													   ,LEFT(@var_CreateDate_wk,19)
													)
												END
											ELSE
												BEGIN
													UPDATE
														G_卸在庫引当F
													SET
														 引当数量 = 引当数量 + @mon_ShoriSuryo
														,ﾕｰｻﾞID = @var_UserId_wk
														,更新日付 = LEFT(@var_CreateDate_wk,19)
													WHERE
														仕入先CD = @num_ShiiresakiCode_wk           AND
														賞味期限 = @ver_Shomikigen                  AND
														ロット番号 = @ver_LotNumber                 AND
														企業CD = @num_KigyoCode_wk                  AND
														営業所CD = @num_EigyoshoCode_wk             AND
														企業伝票番号 = @num_KigyoDenpyoNumber_wk    AND
														業者食材CD = @ver_GyosyaSyokuzaiCode_wk     AND
														年月日 = @var_Nengappi_wk
												END

											IF @mon_Count_nyushukko = 0
												BEGIN
													--[G_卸在庫入出庫F]登録
													INSERT INTO G_卸在庫入出庫F( 
														仕入先CD,業者食材CD,賞味期限,ロット番号,データ種別
														,データ区分,営業所CD,企業CD,年月日,数量,ﾕｰｻﾞID,更新日付
												    )VALUES( 
														@num_ShiiresakiCode_wk
													   ,@ver_GyosyaSyokuzaiCode_wk
													   ,@ver_Shomikigen
													   ,@ver_LotNumber
													   ,'S'
													   ,0
													   ,@num_EigyoshoCode_wk
											           ,@num_KigyoCode_wk
													   ,@var_Nengappi_wk
													   ,-@mon_ShoriSuryo
													   ,@var_UserId_wk
													   ,LEFT(@var_CreateDate_wk,19)
													)
												END
											ELSE
												BEGIN
													UPDATE
														G_卸在庫入出庫F
													SET
														 数量 = 数量 - @mon_ShoriSuryo
														,ﾕｰｻﾞID = @var_UserId_wk
														,更新日付 = LEFT(@var_CreateDate_wk,19)
													WHERE
														仕入先CD = @num_ShiiresakiCode_wk        AND
														業者食材CD = @ver_GyosyaSyokuzaiCode_wk  AND
														賞味期限 = @ver_Shomikigen               AND
														ロット番号 = @ver_LotNumber              AND
														データ種別 = 'S'                         AND
														データ区分 = 0                           AND
														営業所CD = @num_EigyoshoCode_wk          AND
														企業CD = @num_KigyoCode_wk               AND
														年月日 = @var_Nengappi_wk
												END
												
											--帳残ファイルを調整数字で更新
											SET @agstrQuery = ''
											SET @agstrQuery = 'UPDATE G_卸在庫入出庫F SET ' +
															  ' 数量 = G_卸在庫入出庫F.数量 + ' + CONVERT(VARCHAR,@mon_ShoriSuryo) +
											    			  ',ﾕｰｻﾞID = '''  + CONVERT(VARCHAR,@var_UserId_wk) + '''' + 
											                  ',更新日付 = LEFT(''' + CONVERT(VARCHAR,@var_CreateDate_wk) + ''',19) ' + 
											                  'FROM G_卸在庫入出庫F ' +
											                  'INNER JOIN ' +
											                  '    (SELECT TOP 1 * FROM G_卸在庫入出庫F ' +
											                  '    WHERE ' +
											                  '        仕入先CD = ' + CONVERT(VARCHAR,@num_ShiiresakiCode_wk)           + ' AND ' +
											                  '        業者食材CD = ''' + CONVERT(VARCHAR,@ver_GyosyaSyokuzaiCode_wk) + ''' AND ' +
											                  '        賞味期限 = ''' + CONVERT(VARCHAR,@ver_Shomikigen)              + ''' AND ' +
											                  '        ロット番号 = ''' + CONVERT(VARCHAR,@ver_LotNumber)             + ''' AND ' +
											                  '        データ種別 = ''C''                                                   AND ' +
											                  '        データ区分 = 4                                                       AND ' +
											                  '        年月日 >= ''' + CONVERT(VARCHAR,@var_Nengappi_wk) + ''''
											--営業所単位
											IF @num_ZaikoKanriKubun2_wk = 0
												SET @agstrQuery = @agstrQuery + ' AND 営業所CD = ' + CONVERT(VARCHAR,@num_EigyoshoCode_wk)
												
											--企業単位
											IF @num_ZaikoKanriKubun1_wk = 1
												SET @agstrQuery = @agstrQuery + ' AND 企業CD = ' + CONVERT(VARCHAR,@num_KigyoCode_wk)
											--食材単位
											ELSE
												SET @agstrQuery = @agstrQuery + ' AND (企業CD = 0 OR 企業CD = ' + CONVERT(VARCHAR,@num_KigyoCode_wk) + ') '
									                  
									        SET @agstrQuery = @agstrQuery + ') G_更新 ' +
											                  'ON G_卸在庫入出庫F.仕入先CD = G_更新.仕入先CD ' +
											                  'AND G_卸在庫入出庫F.業者食材CD = G_更新.業者食材CD ' +
											                  'AND G_卸在庫入出庫F.賞味期限 = G_更新.賞味期限 ' +
											                  'AND G_卸在庫入出庫F.ロット番号 = G_更新.ロット番号 ' +
											                  'AND G_卸在庫入出庫F.データ種別 = G_更新.データ種別 ' +
											                  'AND G_卸在庫入出庫F.データ区分 = G_更新.データ区分 ' +
											                  'AND G_卸在庫入出庫F.営業所CD = G_更新.営業所CD ' +
											                  'AND G_卸在庫入出庫F.企業CD = G_更新.企業CD ' +
											                  'AND G_卸在庫入出庫F.年月日 = G_更新.年月日 '
											EXEC(@agstrQuery) 
											
											SET @mon_ShoriSuryo = 0
										END
										
								END   --END[3']
								
							/**********【返品】***************************************/
							ELSE
								BEGIN --BIGIN[3'']
									--[G_卸在庫入出庫F]レコード数を取得
									SET @mon_Count_nyushukko = 0
									SELECT 
										@mon_Count_nyushukko = COUNT(*)
									FROM 
										G_卸在庫入出庫F
									WHERE
										仕入先CD = @num_ShiiresakiCode_wk        AND
										業者食材CD = @ver_GyosyaSyokuzaiCode_wk  AND
										賞味期限 = @ver_Shomikigen               AND
										ロット番号 = @ver_LotNumber              AND
										データ種別 = 'N'                         AND
										データ区分 = 2                           AND
										営業所CD = @num_EigyoshoCode_wk          AND
										企業CD = @num_KigyoCode_wk               AND
										年月日 = @var_Nengappi_wk
										
									IF @mon_Count_hikiate = 0
										BEGIN
											INSERT INTO G_卸在庫引当F( 
												仕入先CD,業者食材CD,賞味期限,ロット番号,営業所CD,企業CD,店舗CD
												,企業伝票番号,年月日,引当数量,ﾕｰｻﾞID,更新日付
										    )VALUES( 
												@num_ShiiresakiCode_wk
											   ,@ver_GyosyaSyokuzaiCode_wk
											   ,@ver_Shomikigen
											   ,@ver_LotNumber
											   ,@num_EigyoshoCode_wk
									           ,@num_KigyoCode_wk
											   ,@num_TenpoCode_wk
											   ,@num_KigyoDenpyoNumber_wk
											   ,@var_Nengappi_wk
											   ,-@mon_ShoriSuryo
											   ,@var_UserId_wk
											   ,LEFT(@var_CreateDate_wk,19)
											)
										END
									ELSE
										BEGIN
											UPDATE
												G_卸在庫引当F
											SET
												 引当数量 = 引当数量 - @mon_ShoriSuryo
												,ﾕｰｻﾞID = @var_UserId_wk
												,更新日付 = LEFT(@var_CreateDate_wk,19)
											WHERE
												仕入先CD = @num_ShiiresakiCode_wk           AND
												賞味期限 = @ver_Shomikigen                  AND
												ロット番号 = @ver_LotNumber                 AND
												企業CD = @num_KigyoCode_wk                  AND
												営業所CD = @num_EigyoshoCode_wk             AND
												企業伝票番号 = @num_KigyoDenpyoNumber_wk    AND
												業者食材CD = @ver_GyosyaSyokuzaiCode_wk     AND
												年月日 = @var_Nengappi_wk
										END
													
									IF @mon_Count_nyushukko = 0
										BEGIN
											--[G_卸在庫入出庫F]登録
											INSERT INTO G_卸在庫入出庫F( 
												仕入先CD,業者食材CD,賞味期限,ロット番号,データ種別
												,データ区分,営業所CD,企業CD,年月日,数量,ﾕｰｻﾞID,更新日付
										    )VALUES( 
												@num_ShiiresakiCode_wk
											   ,@ver_GyosyaSyokuzaiCode_wk
											   ,@ver_Shomikigen
											   ,@ver_LotNumber
											   ,'N'
											   ,2
											   ,@num_EigyoshoCode_wk
									           ,@num_KigyoCode_wk
											   ,@var_Nengappi_wk
											   ,@mon_ShoriSuryo
											   ,@var_UserId_wk
											   ,LEFT(@var_CreateDate_wk,19)
											)
										END
									ELSE
										BEGIN
											UPDATE
												G_卸在庫入出庫F
											SET
												 数量 = 数量 + @mon_ShoriSuryo
												,ﾕｰｻﾞID = @var_UserId_wk
												,更新日付 = LEFT(@var_CreateDate_wk,19)
											WHERE
												仕入先CD = @num_ShiiresakiCode_wk        AND
												業者食材CD = @ver_GyosyaSyokuzaiCode_wk  AND
												賞味期限 = @ver_Shomikigen               AND
												ロット番号 = @ver_LotNumber              AND
												データ種別 = 'N'                         AND
												データ区分 = 2                           AND
												営業所CD = @num_EigyoshoCode_wk          AND
												企業CD = @num_KigyoCode_wk               AND
												年月日 = @var_Nengappi_wk
										END
									
									--帳残ファイルを調整数字で更新
									SET @agstrQuery = ''
									SET @agstrQuery = 'UPDATE G_卸在庫入出庫F SET ' +
													  ' 数量 = G_卸在庫入出庫F.数量 - (' + CONVERT(VARCHAR,@mon_ShoriSuryo) + ')' +
									    			  ',ﾕｰｻﾞID = '''  + CONVERT(VARCHAR,@var_UserId_wk) + '''' + 
									                  ',更新日付 = LEFT(''' + CONVERT(VARCHAR,@var_CreateDate_wk) + ''',19) ' + 
									                  'FROM G_卸在庫入出庫F ' +
									                  'INNER JOIN ' +
									                  '    (SELECT TOP 1 * FROM G_卸在庫入出庫F ' +
									                  '    WHERE ' +
									                  '        仕入先CD = ' + CONVERT(VARCHAR,@num_ShiiresakiCode_wk)           + ' AND ' +
									                  '        業者食材CD = ''' + CONVERT(VARCHAR,@ver_GyosyaSyokuzaiCode_wk) + ''' AND ' +
									                  '        賞味期限 = ''' + CONVERT(VARCHAR,@ver_Shomikigen)              + ''' AND ' +
									                  '        ロット番号 = ''' + CONVERT(VARCHAR,@ver_LotNumber)             + ''' AND ' +
									                  '        データ種別 = ''C''                                                   AND ' +
									                  '        データ区分 = 4                                                       AND ' +
									                  '        年月日 >= ''' + CONVERT(VARCHAR,@var_Nengappi_wk) + ''''
									--営業所単位
									IF @num_ZaikoKanriKubun2_wk = 0
										SET @agstrQuery = @agstrQuery + ' AND 営業所CD = ' + CONVERT(VARCHAR,@num_EigyoshoCode_wk)
										
									--企業単位
									IF @num_ZaikoKanriKubun1_wk = 1
										SET @agstrQuery = @agstrQuery + ' AND 企業CD = ' + CONVERT(VARCHAR,@num_KigyoCode_wk)
									--食材単位
									ELSE
										SET @agstrQuery = @agstrQuery + ' AND (企業CD = 0 OR 企業CD = ' + CONVERT(VARCHAR,@num_KigyoCode_wk) + ') '
							                  
							        SET @agstrQuery = @agstrQuery + ') G_更新 ' +
									                  'ON G_卸在庫入出庫F.仕入先CD = G_更新.仕入先CD ' +
									                  'AND G_卸在庫入出庫F.業者食材CD = G_更新.業者食材CD ' +
									                  'AND G_卸在庫入出庫F.賞味期限 = G_更新.賞味期限 ' +
									                  'AND G_卸在庫入出庫F.ロット番号 = G_更新.ロット番号 ' +
									                  'AND G_卸在庫入出庫F.データ種別 = G_更新.データ種別 ' +
									                  'AND G_卸在庫入出庫F.データ区分 = G_更新.データ区分 ' +
									                  'AND G_卸在庫入出庫F.営業所CD = G_更新.営業所CD ' +
									                  'AND G_卸在庫入出庫F.企業CD = G_更新.企業CD ' +
									                  'AND G_卸在庫入出庫F.年月日 = G_更新.年月日 '
									EXEC(@agstrQuery) 
									
									SET @mon_ShoriSuryo = 0
										
								END   --END[3'']

							--最終処理キーを保持
							SET @mon_ShoriSuryo = @mon_ShoriSuryo
							SET @mon_Count = @mon_Count
							SET @ver_LotNumber_end = @ver_LotNumber
							SET @ver_Shomikigen_end = @ver_Shomikigen
							SET @num_ShiiresakiCode_end = @num_ShiiresakiCode_wk
							SET @ver_GyosyaSyokuzaiCode_end = @ver_GyosyaSyokuzaiCode_wk
							SET @num_EigyoshoCode_end = @num_EigyoshoCode_wk
							SET @num_KigyoCode_end = @num_KigyoCode_wk
							
						END   --END[3]

				--●②[G_卸在庫F]次レコードの読み込み●
				FETCH NEXT FROM csrOroshiZaiko INTO
					 @ver_LotNumber,@ver_Shomikigen,@mon_Rironzan,@num_ShiiresakiCode
					 ,@ver_GyosyaSyokuzaiCode,@num_EigyoshoCode,@num_KigyoCode,@num_SuryoFlag,@num_SuryoZeroFlag
				END
				
				IF @mon_ShoriSuryo > 0 --処理残あり
					BEGIN
						/**********【出荷】***************************************/
						UPDATE
							G_卸在庫引当F
						SET
							 引当数量 = 引当数量 + @mon_ShoriSuryo
							,ﾕｰｻﾞID = @var_UserId_wk
							,更新日付 = LEFT(@var_CreateDate_wk,19)
						WHERE
							仕入先CD = @num_ShiiresakiCode_end          AND
							業者食材CD = @ver_GyosyaSyokuzaiCode_end    AND
							賞味期限 = @ver_Shomikigen_end              AND
							ロット番号 = @ver_LotNumber_end             AND
							企業CD = @num_KigyoCode_end                 AND
							営業所CD = @num_EigyoshoCode_end            AND
							企業伝票番号 = @num_KigyoDenpyoNumber_wk    AND
							年月日 = @var_Nengappi_wk
						
						IF @mon_Count = 0
							BEGIN
								--[G_卸在庫入出庫F]登録
								INSERT INTO G_卸在庫入出庫F( 
									仕入先CD,業者食材CD,賞味期限,ロット番号,データ種別
									,データ区分,営業所CD,企業CD,年月日,数量,ﾕｰｻﾞID,更新日付
							    )VALUES( 
									@num_ShiiresakiCode_end
								   ,@ver_GyosyaSyokuzaiCode_end
								   ,@ver_Shomikigen
								   ,@ver_LotNumber
								   ,'S'
								   ,0
								   ,@num_EigyoshoCode_end
						           ,@num_KigyoCode_end
								   ,@var_Nengappi_wk
								   ,-@mon_ShoriSuryo
								   ,@var_UserId_wk
								   ,LEFT(@var_CreateDate_wk,19)
								)
							END
						ELSE
							BEGIN
								UPDATE
									G_卸在庫入出庫F
								SET
									 数量 = 数量 - @mon_ShoriSuryo
									,ﾕｰｻﾞID = @var_UserId_wk
									,更新日付 = LEFT(@var_CreateDate_wk,19)
								WHERE
									仕入先CD = @num_ShiiresakiCode_end           AND
									業者食材CD = @ver_GyosyaSyokuzaiCode_end     AND
									賞味期限 = @ver_Shomikigen_end               AND
									ロット番号 = @ver_LotNumber_end              AND
									データ種別 = 'S'                             AND
									データ区分 = 0                               AND
									営業所CD = @num_EigyoshoCode_end             AND
									企業CD = @num_KigyoCode_end                  AND
									年月日 = @var_Nengappi_wk
							END
							
							--帳残ファイルを調整数字で更新
							SET @agstrQuery = ''
							SET @agstrQuery = 'UPDATE G_卸在庫入出庫F SET ' +
											  ' 数量 = G_卸在庫入出庫F.数量 + ' + CONVERT(VARCHAR,@mon_ShoriSuryo) +
							    			  ',ﾕｰｻﾞID = '''  + CONVERT(VARCHAR,@var_UserId_wk) + '''' + 
							                  ',更新日付 = LEFT(''' + CONVERT(VARCHAR,@var_CreateDate_wk) + ''',19) ' + 
							                  'FROM G_卸在庫入出庫F ' +
							                  'INNER JOIN ' +
							                  '    (SELECT TOP 1 * FROM G_卸在庫入出庫F ' +
							                  '    WHERE ' +
							                  '        仕入先CD = ' + CONVERT(VARCHAR,@num_ShiiresakiCode_end)           + ' AND ' +
							                  '        業者食材CD = ''' + CONVERT(VARCHAR,@ver_GyosyaSyokuzaiCode_end) + ''' AND ' +
							                  '        賞味期限 = ''' + CONVERT(VARCHAR,@ver_Shomikigen_end)              + ''' AND ' +
							                  '        ロット番号 = ''' + CONVERT(VARCHAR,@ver_LotNumber_end)             + ''' AND ' +
							                  '        データ種別 = ''C''                                                   AND ' +
							                  '        データ区分 = 4                                                       AND ' +
							                  '        年月日 >= ''' + CONVERT(VARCHAR,@var_Nengappi_wk) + ''''
							--営業所単位
							IF @num_ZaikoKanriKubun2_wk = 0
								SET @agstrQuery = @agstrQuery + ' AND 営業所CD = ' + CONVERT(VARCHAR,@num_EigyoshoCode_end)
								
							--企業単位
							IF @num_ZaikoKanriKubun1_wk = 1
								SET @agstrQuery = @agstrQuery + ' AND 企業CD = ' + CONVERT(VARCHAR,@num_KigyoCode_end)
							--食材単位
							ELSE
								SET @agstrQuery = @agstrQuery + ' AND (企業CD = 0 OR 企業CD = ' + CONVERT(VARCHAR,@num_KigyoCode_end) + ') '
					                  
					        SET @agstrQuery = @agstrQuery + ') G_更新 ' +
							                  'ON G_卸在庫入出庫F.仕入先CD = G_更新.仕入先CD ' +
							                  'AND G_卸在庫入出庫F.業者食材CD = G_更新.業者食材CD ' +
							                  'AND G_卸在庫入出庫F.賞味期限 = G_更新.賞味期限 ' +
							                  'AND G_卸在庫入出庫F.ロット番号 = G_更新.ロット番号 ' +
							                  'AND G_卸在庫入出庫F.データ種別 = G_更新.データ種別 ' +
							                  'AND G_卸在庫入出庫F.データ区分 = G_更新.データ区分 ' +
							                  'AND G_卸在庫入出庫F.営業所CD = G_更新.営業所CD ' +
							                  'AND G_卸在庫入出庫F.企業CD = G_更新.企業CD ' +
							                  'AND G_卸在庫入出庫F.年月日 = G_更新.年月日 '
							EXEC(@agstrQuery) 
					END
					
			END   ---BIGIN[[G_卸在庫F]データあり]
			
		--◆②[G_卸在庫F]カーソルを閉じる◆
		CLOSE csrOroshiZaiko

		--◆②[G_卸在庫F]カーソルを削除◆
		DEALLOCATE csrOroshiZaiko

	END --●●●●●●●●↑伝票更新ではない場合⇒在庫より引当↑●●●●●●●●●●●●●●●●●●●●●●●●●●●

		select @errcd = @@error
		IF @errcd <> 0 GOTO Error_Proc
	
--●①[WG_卸在庫引当食材]次レコードの読み込み●
FETCH NEXT FROM csrHikiateSyokuzai INTO
	 @num_ZaikoKanriKubun1_wk,@num_ZaikoKanriKubun2_wk,@num_ShiiresakiCode_wk,@ver_GyosyaSyokuzaiCode_wk,@num_EigyoshoCode_wk
	,@num_KigyoCode_wk,@num_TenpoCode_wk,@num_DataKubun_wk,@mon_Suryo_wk,@num_KigyoDenpyoNumber_wk,@num_GyoNumber_wk,@var_Nengappi_wk
	,@num_SyukkaKanoKigen_wk,@var_UserId_wk,@var_CreateDate_wk
END --END★★★①取得レコード数(明細)分繰り返す★★★

--◆①[WG_卸在庫引当食材]カーソルを閉じる◆
CLOSE csrHikiateSyokuzai

--◆①[WG_卸在庫引当食材]カーソルを削除◆
DEALLOCATE csrHikiateSyokuzai

IF @errcd_gyo <> '' SET @errcd = CONVERT(NUMERIC,@errcd_gyo)

/* エラー時処理 */
Error_Proc:
	RETURN @errcd
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
