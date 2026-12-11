'use client';

import React, { useEffect, useState } from 'react';
import { useT } from '@gitroom/react/translation/get.transation.service.client';
import dynamic from 'next/dynamic';
import AuthenticationComponent from '@gitroom/frontend/components/settings/authentication.component';
import EmailNotificationsComponent from '@gitroom/frontend/components/settings/email-notifications.component';
import ShortlinkPreferenceComponent from '@gitroom/frontend/components/settings/shortlink-preference.component';
import DeleteAccountComponent from '@gitroom/frontend/components/settings/delete-account.component';
import { getCreatePostShortcut } from '@gitroom/frontend/components/launches/create-post.shortcut';

const MetricComponent = dynamic(
  () => import('@gitroom/frontend/components/settings/metric.component'),
  {
    ssr: false,
  }
);

export const GlobalSettings = () => {
  const t = useT();
  const [createPostShortcut, setCreatePostShortcut] = useState('');

  useEffect(() => {
    setCreatePostShortcut(getCreatePostShortcut(navigator.platform).label);
  }, []);

  return (
    <div className="flex flex-col">
      <h3 className="text-[20px]">{t('global_settings', 'Global Settings')}</h3>
      <AuthenticationComponent />
      <MetricComponent />
      <EmailNotificationsComponent />
      <ShortlinkPreferenceComponent />
      <section className="my-[16px] bg-sixth border-fifth border rounded-[4px] p-[24px] flex flex-col gap-[16px]">
        <h4>{t('keyboard_shortcuts', 'Keyboard Shortcuts')}</h4>
        <div className="flex items-center justify-between gap-[12px]">
          <span>{t('create_new_post', 'Create Post')}</span>
          <kbd>{createPostShortcut}</kbd>
        </div>
      </section>
      <DeleteAccountComponent />
    </div>
  );
};
