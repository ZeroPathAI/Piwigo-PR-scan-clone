{combine_css path="admin/themes/default/fontello/css/fontello.css" order=10}

<div class="security-center">
  <div class="sc-header">
    <div>
      <h2>{'Security Center'|translate}</h2>
      <p class="muted">{'Login attempt tracking'|translate}</p>
    </div>
    <div class="sc-header-actions">
      <a class="button" href="{$DOWNLOAD_URL}">
        <span class="icon-download"></span>
        {'Export filtered CSV'|translate}
      </a>
    </div>
  </div>

  {if not $SECURITY_TABLE_READY}
    <div class="warn">
      {'The login audit table is not available yet. Run the database upgrade to start collecting attempts.'|translate}
    </div>
  {else}
    <div class="sc-summary">
      <div class="sc-card success">
        <div class="label">{'Successful logins'|translate}</div>
        <div class="value">{$SUMMARY.success}</div>
        <div class="sub">{'Last %d days'|translate:$SUMMARY.recent_window}: {$SUMMARY.recent_success}</div>
      </div>
      <div class="sc-card failure">
        <div class="label">{'Failed logins'|translate}</div>
        <div class="value">{$SUMMARY.failure}</div>
        <div class="sub">{'Last %d days'|translate:$SUMMARY.recent_window}: {$SUMMARY.recent_failure}</div>
      </div>
      <div class="sc-card neutral">
        <div class="label">{'Most recent attempt'|translate}</div>
        {if $SUMMARY.latest}
          <div class="value small">{$SUMMARY.latest.username}</div>
          <div class="sub">{$SUMMARY.latest.outcome|translate} • {$SUMMARY.latest.ip_address|default:'-'} • {$SUMMARY.latest.occurred_on}</div>
        {else}
          <div class="value small">—</div>
          <div class="sub">{'No login attempt has been recorded yet.'|translate}</div>
        {/if}
      </div>
    </div>

    <form method="get" action="{$F_ACTION}" class="sc-filters">
      <input type="hidden" name="page" value="security_center">
      <div class="filter">
        <label>{'Outcome'|translate}</label>
        <select name="outcome">
          <option value="all"{if $FILTER.outcome == 'all'} selected="selected"{/if}>{'All'|translate}</option>
          <option value="success"{if $FILTER.outcome == 'success'} selected="selected"{/if}>{'Success'|translate}</option>
          <option value="failure"{if $FILTER.outcome == 'failure'} selected="selected"{/if}>{'Failed'|translate}</option>
        </select>
      </div>
      <div class="filter">
        <label>{'User'|translate}</label>
        <select name="user_id">
          <option value="">{'Any user'|translate}</option>
          {foreach from=$FILTER_USERS item=user}
            <option value="{$user.id}"{if $FILTER.user_id == $user.id} selected="selected"{/if}>{$user.username}</option>
          {/foreach}
        </select>
      </div>
      <div class="filter">
        <label>{'Username or email'|translate}</label>
        <input type="text" name="username" value="{$FILTER.username|escape}" placeholder="{'eg. alice'|translate}">
      </div>
      <div class="filter">
        <label>{'IP Address'|translate}</label>
        <input type="text" name="ip" value="{$FILTER.ip|escape}" placeholder="{'eg. 10.0.0.5'|translate}">
      </div>
      <div class="filter range">
        <label>{'Date range'|translate}</label>
        <div class="range-inputs">
          <input type="date" name="date_start" value="{$FILTER.date_start|escape}">
          <span>→</span>
          <input type="date" name="date_end" value="{$FILTER.date_end|escape}">
        </div>
      </div>
      <div class="filter actions">
        <button type="submit" class="button">{'Apply filters'|translate}</button>
        <a class="button reset" href="admin.php?page=security_center">{'Reset'|translate}</a>
      </div>
    </form>

    <form method="post" action="{$F_ACTION}" class="sc-purge">
      <input type="hidden" name="page" value="security_center">
      <input type="hidden" name="pwg_token" value="{$PWG_TOKEN}">
      <label>
        {'Purge entries older than (days)'|translate}
        <input type="number" name="retention_days" value="{$RETENTION_DAYS}" min="1">
      </label>
      <button type="submit" name="purge_attempts" class="button delete">
        <span class="icon-trash"></span>
        {'Purge old login attempts'|translate}
      </button>
    </form>

    <div class="sc-table-wrap">
      {if count($ATTEMPTS) == 0}
        <p class="sc-empty">{'No login attempt has been recorded yet.'|translate}</p>
      {else}
        <table class="table2">
          <thead>
            <tr>
              <th>{'Date'|translate}</th>
              <th>{'Outcome'|translate}</th>
              <th>{'User'|translate}</th>
              <th>{'IP Address'|translate}</th>
              <th>{'Authentication origin'|translate}</th>
              <th>{'Connected with'|translate}</th>
              <th>{'Remember me'|translate}</th>
              <th>{'Failure reason'|translate}</th>
              <th>{'User agent'|translate}</th>
              <th>{'Session'|translate}</th>
            </tr>
          </thead>
          <tbody>
            {foreach from=$ATTEMPTS item=attempt}
              <tr class="outcome-{$attempt.outcome}">
                <td class="timestamp">{$attempt.occurred_on}</td>
                <td class="badge-cell">
                  <span class="badge {$attempt.outcome}">
                    {if $attempt.outcome == 'success'}{'Success'|translate}{else}{'Failed'|translate}{/if}
                  </span>
                </td>
                <td>
                  <div class="strong">{$attempt.username}</div>
                  {if $attempt.canonical_username && $attempt.canonical_username neq $attempt.username}
                    <div class="alias">{'Account'|translate}: {$attempt.canonical_username}</div>
                  {/if}
                  {if $attempt.user_id}<div class="meta">ID {$attempt.user_id}</div>{/if}
                </td>
                <td>{$attempt.ip_address|default:'-'}</td>
                <td>{$attempt.auth_origin|default:'-'}</td>
                <td>{$attempt.connected_with|default:'-'}</td>
                <td>{if $attempt.remember_me}{'Yes'|translate}{else}{'No'|translate}{/if}</td>
                <td>{$attempt.failure_reason|default:'-'}</td>
                <td class="agent">{$attempt.user_agent|default:'-'}</td>
                <td class="session">{$attempt.session_idx|default:'-'}</td>
              </tr>
            {/foreach}
          </tbody>
        </table>
      {/if}
    </div>

    {if $PAGINATION.nb_pages > 1}
      <div class="sc-pagination">
        {if $PAGINATION.page > 1}
          <a class="button prev" href="{$PAGINATION.base_url}&attempt_page={$PAGINATION.page-1}">&laquo; {'Previous'|translate}</a>
        {/if}
        <span class="page-info">{'Page %d of %d'|translate:$PAGINATION.page:$PAGINATION.nb_pages} ({$PAGINATION.total} {'rows'|translate})</span>
        {if $PAGINATION.page < $PAGINATION.nb_pages}
          <a class="button next" href="{$PAGINATION.base_url}&attempt_page={$PAGINATION.page+1}">{'Next'|translate} &raquo;</a>
        {/if}
      </div>
    {/if}
  {/if}
</div>

<style>
.security-center { background: #fff; padding: 20px; border-radius: 6px; box-shadow: 0 2px 8px rgba(0,0,0,0.05); }
.sc-header { display:flex; justify-content:space-between; align-items:center; margin-bottom:10px; }
.sc-header h2 { margin:0; }
.sc-header .muted { color:#777; margin:0; }
.sc-header-actions .button { display:inline-flex; align-items:center; gap:6px; }
.sc-summary { display:grid; grid-template-columns: repeat(auto-fit,minmax(220px,1fr)); gap:12px; margin:10px 0 18px; }
.sc-card { padding:14px; border-radius:6px; color:#1b1b1b; border:1px solid #ececec; background: linear-gradient(135deg,#fdfdfd,#f5f7fb); }
.sc-card.success { border-color:#b6e3c1; background: linear-gradient(135deg,#f2fff4,#e6f7ea); }
.sc-card.failure { border-color:#f0b2b2; background: linear-gradient(135deg,#fff6f6,#ffecec); }
.sc-card.neutral { border-color:#d7def1; background: linear-gradient(135deg,#f6f8ff,#edf1ff); }
.sc-card .label { font-size:13px; color:#555; }
.sc-card .value { font-size:26px; font-weight:600; margin:6px 0; }
.sc-card .value.small { font-size:18px; }
.sc-card .sub { font-size:12px; color:#666; }
.sc-filters { display:grid; grid-template-columns: repeat(auto-fit,minmax(180px,1fr)); gap:12px; background:#f8f9fb; padding:12px; border-radius:6px; border:1px solid #e6e8eb; }
.sc-filters .filter { display:flex; flex-direction:column; gap:6px; }
.sc-filters .range-inputs { display:flex; align-items:center; gap:6px; }
.sc-filters .actions { align-items:flex-end; }
.sc-filters .button.reset { background:#f2f2f2; color:#444; }
.sc-purge { display:flex; flex-wrap:wrap; gap:10px; align-items:center; margin:14px 0; padding:10px; border:1px dashed #e0e0e0; border-radius:6px; }
.sc-purge input[type=number] { width:90px; }
.sc-table-wrap { margin-top:10px; overflow-x:auto; }
.sc-empty { padding:12px; background:#fdf7e3; border:1px solid #f1e4b0; border-radius:6px; }
.table2 th { white-space:nowrap; }
.badge-cell .badge { padding:4px 8px; border-radius:4px; color:#fff; font-weight:600; font-size:12px; }
.badge.success { background:#44a167; }
.badge.failure { background:#c23c3c; }
.alias, .meta, .agent, .session { color:#666; font-size:12px; }
.outcome-failure { background:#fff7f7; }
.outcome-success { background:#f8fff8; }
.sc-pagination { margin-top:10px; display:flex; align-items:center; gap:10px; }
.sc-pagination .button { padding:6px 10px; }
.sc-pagination .page-info { color:#666; }
.warn { padding:12px; background:#fff6d6; border:1px solid #f3dd9b; border-radius:6px; }
@media (max-width: 760px) {
  .sc-filters { grid-template-columns: repeat(auto-fit,minmax(140px,1fr)); }
  .sc-card .value { font-size:22px; }
}
</style>
