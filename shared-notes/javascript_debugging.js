// console filter: -standardized -non-passive

////////////////
console.warn("common.js: 2023-10-18 14:00");

window.toJSON = function(obj) { return JSON.stringify(obj, ", ", 2); }
window.toKeys = function(obj) {
  const keys = [];
  for (k in obj) { keys.push(k); }
  return keys;
}
window.log = function(msg, sev="debug", showAlert) {
  const logLine = (sev.toUpperCase() + ": ").padEnd(" ",7) + msg;
  console[sev](logLine);
  if (showAlert || (showAlert !== false && ["warn","error"].includes(sev))) alert(logLine);
}
window.logObj = function(obj, prefix="", sev="debug", showAlert) {
    log(prefix + toJSON(obj), sev, showAlert);  
}
window.logKeys = function(obj, prefix="", sev="debug", showAlert) {
    log(prefix + toJSON(toKeys(obj)), sev, showAlert);  
}
window.logAttrs = function(obj, attrs, prefix = "", sev="debug", showAlert) {
    const pairs = [];
    attrs.forEach(function(attr) { pairs.push(attr + ": " + obj[attr]); });
    log(prefix + pairs.join(", "), sev, showAlert);  
}

window.$ = window.jQuery;
window.WM = {};

WM.pushed_events = [];
window.push_event = function(event) {
    logObj(event, "START push_event: event[" + WM.pushed_events.length + "]=");
    if (!event) return;
    
    WM.pushed_events.push(WM.pushed_event = event);
    log(" .. pushed_events.length=" + WM.pushed_events.length);

    const data = event.data;
    logObj(data, " .. data=");
    if (!data) return;

    if (data.stop) {
      log(" .. stopping propagation, default")
      event.stopPropagation();
      event.preventDefault();
    }
    else {
      log(" .. NOT stopping propagation")
    }
}

window.arrayItemForProp = function(array, propName, propValue) {
  for (i in array) {if (propValue == array[i][propName]) return array[i]; }
}

window.arrayValuesForProp = function(array, propName) {
  const h = {};
  for (let i = 0; i < array.length; ++i) {
    const v = "" + array[i][propName];
    h[v] = (h[v] || 0) + 1;
  }
  return h;
}

WM.launcherContainers = $(".walkme-launcher-container");
WM.textLaunchers = $(".walkme-text-launcher");
WM.launcherImageDivs = $(".walkme-launcher-image-div");

// WM.launcherContainerId_713330_HELLO = $(".walkme-launcher-container-id-713330");
WM.launcherId_713330_HELLO = $(".walkme-launcher-id-713330");
// WM.customLauncher_564437_HELLO = $(".custom-launcher-564437");

WM.launcherId_717719_Icon_Button_SSO = $(".walkme-launcher-id-717719");
WM.customLauncher_567825_Icon_Button_SSO = $(".custom-launcher-567825");

WM.textLaunchers.on("click", {stopPropagation:true}, window.push_event)
WM.textLaunchers.off("click")

WM.ctx = _walkmeInternals.ctx

// TEST: findHrefForLauncher(713330); // "Url":"https://success.accertify.com/Data_Validation_Service_Resources"
// TEST: findHrefForLauncher(717719); // "href":"https://success.accertify.com/Accertify_Technical_Documentation/Fraud"
window.findHrefForLauncher = function(launcherId) {
  log("START findHrefForLauncher, launcherId=" + launcherId);

  const ctx = _walkmeInternals.ctx;

  const launcher = ctx.get("LaunchersManager").getById(launcherId);
  WM.last_launcher = launcher;
  if (!launcher) {
    log("No Launcher found, Id=" + launcherId, "error");
    return;
  }
  
  const action = launcher.Settings && launcher.Settings.action;
  WM.last_action = action;
  if (!action) {
    log("No Settings.action key(s) for Launcher, id=" + launcherId, "error");
    return;
  }
  const actionArgs = action.arguments;
  WM.last_actionArgs = actionArgs;
  if (!actionArgs) {
    log("No Settings.action.arguments key(s) for Launcher, id=" + launcherId, "error");
    return;
  }

  let href = undefined;
  if (action.actionType == "shoutOut") {
    const shoutOutId = actionArgs.id;
    // log(" .. shoutOutId=" + shoutOutId);
    href = findHrefForShoutOut(shoutOutId);
  }
  else if (action.actionType == "playContent") {
    const contentId = actionArgs.contentId;
    href = findHrefForContent(contentId);
  }
  else {
    log(" .. actionType not 'shoutOut' or 'playContent': " + action.actionType)
  }

  log("FINISH findHrefForLauncher, href=" + href);
  return href;
}

// TEST: findHrefForContent(487868) // "Url":"https://success.accertify.com/Data_Validation_Service_Resources"
window.findHrefForContent = function(contentId) {
  log("START findHrefForContent, contentId=" + contentId);
  const ctx = _walkmeInternals.ctx;
  const content = ctx.get("ContentsManager").getById(contentId);
  WM.last_content = content;
  if (!content) {
    log("No Content found, Id=" + contentId, "error");
    return;
  }
  const href = content.Url;
  log("FINISH findHrefForContent, href=" + href);
  return href;
}

// TEST: findHrefForShoutOut(505014); // 
window.findHrefForShoutOut = function(shoutOutId) {
  log("START findHrefForShoutOut, shoutOutId=" + shoutOutId);

  const ctx = _walkmeInternals.ctx;

  const shoutOut = ctx.get("ShoutOutsManager").getById(shoutOutId);
  WM.last_shoutOut = shoutOut;
  if (!shoutOut) {
    log("No ShoutOut found for shoutOutId=" + shoutOutId, "error");
    return;
  }
  const rootVisualElement = shoutOut.VisualDesign && shoutOut.VisualDesign.RootVisualElement;
  WM.last_rootVisualElement = rootVisualElement;
  if (!rootVisualElement) {
    log("No VisualDesign.RootVisualElement key(s) for ShoutOut, id=" + shoutOutId, "error");
    return;
  }

  const href = findHrefInChildElem(rootVisualElement);
  log("FINISH findHrefForShoutOut, href=" + href);
  return href;
}
window.findHrefInChildElem = function(elem) {
  if (!elem) {
    return null;
  }
  let href = elem.Action && elem.Action.href;
  if (href) {
    return href;
  }
  for (let i = 0; i < elem.ChildElements.length; ++i) {
    const ce = elem.ChildElements[i];
    if (href = findHrefInChildElem(ce)) {
      return href;
    }
  }
}

// TEST: findHrefsForShoutOut(505014);
// "href":"/Accertify_Technical_Documentation/Fraud"
// "href":"/Media"
window.findHrefsForShoutOut = function(shoutOutId) {
  log("START findHrefsForShoutOut, shoutOutId=" + shoutOutId);

  const ctx = _walkmeInternals.ctx;

  const shoutOut = ctx.get("ShoutOutsManager").getById(shoutOutId);
  WM.last_shoutOut = shoutOut;
  if (!shoutOut) {
    log("No ShoutOut found for shoutOutId=" + shoutOutId, "error");
    return;
  }
  const rootVisualElement = shoutOut.VisualDesign && shoutOut.VisualDesign.RootVisualElement;
  WM.last_rootVisualElement = rootVisualElement;
  if (!rootVisualElement) {
    log("No VisualDesign.RootVisualElement key(s) for ShoutOut, id=" + shoutOutId, "error");
    return;
  }

  const hrefs = [];
  findHrefsInChildElem(rootVisualElement, hrefs);
  logObj(hrefs, "FINISH findHrefsForShoutOut, hrefs: ");
  return hrefs;
}
window.findHrefsInChildElem = function(elem, accum) {
  log("START findHrefsInChildElem, !! elem: " + !!elem + ", accum.length: " + accum.length);
  let foundHref = false;
  if (!elem) return foundHref;
  log(" .. elem.Id: " + elem.Id + ", elem.Name: " + elem.Name);

  const href = elem.Action && elem.Action.href;
  if (href) {
    foundHref = true;
    accum.push(elem);
    log(" .. href: " + href + ", accum.length: " + accum.length);
  }

  if (!elem.ChildElements) {
    log (" .. !elem.ChildElements, foundHref: " + foundHref);
    return foundHref;
  }
  for (let i = 0; i < elem.ChildElements.length; ++i) {
    const ce = elem.ChildElements[i];
    log(" .. ce: [" + (i+1) + "/" + elem.ChildElements.length + "], ce.Id: " + ce.Id + ", foundHref: " + foundHref);
    if (findHrefsInChildElem(ce, accum)) {
      accum.push(elem);
      foundHref = true;
    }
  }

  return foundHref;
}

////////////

WM.mindTouchLinkHandler_events ||= [];
WM.mindTouchLinkHandler_elements ||= [];
window.mindTouchLinkHandler = function(event) {
    logObj(event, "START mindTouchLinkHandler: event=");
    WM.mindTouchLinkHandler_events.push(event);
    WM.mindTouchLinkHandler_event = event;
    
    const elem = $(this);
    logObject(elem, " .. elem=");
    WM.mindTouchLinkHandler_elements.push(elem);
    WM.mindTouchLinkHandler_elements = elem;
    
    const href = elem.href || elem.attr("href");
    log(".. href: " + href);
    if (href && href.startsWith("https://success.accertify.com")) {
        event.preventDefault();
        goToMindTouch(href);
    }
}

WM.walkme_event_events ||= [];
window.walkme_event = function(event) {
    logObj(event, "START walkme_event: event[" + WM.walkme_event_events.length + "]=");
    WM.walkme_event_events.push(event)
    WM.walkme_event_event = event;

    if (event.Type === "BalloonCreated") {
        const elems = jQuery(".walkme-custom-balloon-content a[href^='https://success.accertify.com']").on("click", mindTouchLinkHandler);
        log(".. bound " + elems.length + " walkme-custom-balloon-content anchor tags to mindTouchLinkHandler");
    }
}

window.bindMindTouchLinkHandlers = function() {
    log("START bindMindTouchLinkHandlers");
    const elems = jQuery("a[href^='https://success.accertify.com']").on("click", mindTouchLinkHandler);
    log(".. bound " + elems.length + " anchor tags to mindTouchLinkHandler");
}

jQuery(function() {
    log("START $(document).ready");
    window.bindMindTouchLinkHandlers();
})

////////////////


WM.API = WalkMeAPI;
WM.flows = WalkMeAPI.getFlows();
WM.launchers = WalkMeAPI.getLaunchers();
WM.objectsTree = WalkMeAPI.getObjectsTree();
WM.shoutOuts = WalkMeAPI.getShoutOuts();

WM.PlayerAPI = WalkMePlayerAPI;

WM._wm = _walkMe; // circular json (_ctx)
WM.uiUtils = _walkMe.getUiUtils(); // circular json (default)
WM.rm  = _walkMe.ResourceManager;
WM.ssm = _walkMe.getServerStorageManager();
WM.csm = _walkMe.getClientStorageManager();
WM.smi = _walkMe.getStorageManagerInstance();

WM._Internals = _walkmeInternals; // circular json (_ctx)


WalkMeAPI.getFlows().forEach(function(it) { log(it.Name); })
WalkMeAPI.getFlows().forEach(function(it) { 
  logAttrs(it, ["FlowId", "Id", "IsFlow", "Name", "ResourceId"]); 
})

WalkMeAPI.getLaunchers().forEach(function(it) { log(toJSON(it)); })
WalkMeAPI.getLaunchers().forEach(function(it) { 
  logAttrs(it, ["Id", "Guid", "Host", "Name", "OrderIndex", "Position", "ResourceId"]); 
  logObj([it.IdentifySettings, it.Settings]); 
})

WalkMeAPI.getObjectsTree().forEach(function(it) { log(it.getTitle()); })
WalkMeAPI.getObjectsTree().forEach(function(it) { 
  log("ObjectsTree: "
  + "contentType: " + it.getContentType()
  + ", description: '" + it.getDescription() + "'"
  + ", keywords: '" + toJSON(it.getKeywords())
  + ", title: '" + it.getTitle() + "'"
  + ", type: '" + it.getType() + "'"
  + ", isActive: " + it.isActive()
  + ", isVisible: " + it.isVisible()
  );
})


WalkMeAPI.getShoutOuts().forEach(function(it) { 
  logAttrs(it, ["Id", "Name", "Description", "DisplayerId", "Guid", "OrderIndex", "ResourceId"], "ShoutOut: "); 
  logObj(it.VisualDesign, "- VisualDesign: ");
})

WM.launcher2 = WM.launchers[2];

WalkMeAPI methods:
  - activateDeployable(t,n,e,i)
  - changeLanguage(t,n)
  - conditions.handlers.registerAsync()
  - debug
  - enableLogs(t)
  - getAllLanguages()       // []
  - getCurrentLanguage()    // ""
  - getDeployableId(t,n)
  - getFlows()              // returns 71, all with Id but only those with IsFlow have FlowIds
  - getLastSegmentsResults()
  - getLaunchers()          // returns 4
  - getObjectsTree()        // returns 3: Tutorials, Tasks, Getting Started
  - getPlayInitiatorEnum    // returns: NONE:0, WIDGET:1, API:2, LAUNCHER:3, TASK:4, BRANCHING:5, AUTOSTART:6, PERMALINK:7, BBCODE:8, CHAT_AGENT:9, SHOUTOUT:10, WALKTHRU:11, STEP:12, ATTENTION_GRABBER:13, FLOW_STEP:14, COURSE:15, CUSTOMIZATION:16, RESTART_SWT:17
  - getShoutOuts()          // returns 2: 505014 (download button, SC file), 145846 (wm support test)
  - getSmartTips
  - getSupportedLanguages
  - getSurveys()            // []
  - getTasks()              // returns 5
  - getTree()               // returns 3
  - getWalkthrus()          // []
  - getWidgetInitialState
  - getWidgetMode
  - isDeployableVisible
  - launchTracker
  - loadTasks
  - log
  - registerApplication
  - setAnalyticsCustomField
  - setAnalyticsProperty
  - setWidgetMode
  - startContentById(t,n,e)
  - startFlowById
  - startShoutOutById(t,n)
  - startSurveyById
  - stopFlow
  - storage.getAll(), etc.
  - toggleSegmentResults
  - triggerPageChange
  - triggerUIChange

// -- -- --

log("Starting goToMindTouch, pageUrl=" + pageUrl);
log("getMindTouchUrl: opened window object is invalid", "error");
log("walkme_event: " + event.Type);
